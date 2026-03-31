// Send Reminders Edge Function
// Runs via cron to send push notifications and emails for upcoming fairs
// Should be triggered daily

import { createClient } from 'npm:@supabase/supabase-js@2'

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!
const SUPABASE_SERVICE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
const FCM_SERVER_KEY = Deno.env.get('FCM_SERVER_KEY') // Optional: for Android push

interface Reminder {
  id: number
  user_id: string
  fair_id: number
  remind_at: string
  reminder_type: 'push' | 'email' | 'both'
  profiles: {
    display_name: string
    fcm_token: string | null
    apns_token: string | null
    notification_settings: {
      push_enabled: boolean
      email_reminders: boolean
    }
  }
  fairs: {
    name: string
    start_date: string
    city: string
    country_code: string
  }
}

Deno.serve(async (req: Request): Promise<Response> => {
  // Verify this is a cron job or authenticated admin request
  const authHeader = req.headers.get('Authorization')
  
  // In production, you'd verify a secret or admin token here
  // For now, we'll accept service role requests
  
  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY)
    
    const now = new Date()
    const fiveMinutesFromNow = new Date(now.getTime() + 5 * 60 * 1000)
    
    // Fetch pending reminders that should be sent now
    const { data: reminders, error } = await supabase
      .from('reminders')
      .select(`
        id,
        user_id,
        fair_id,
        remind_at,
        reminder_type,
        profiles (
          display_name,
          fcm_token,
          apns_token,
          notification_settings
        ),
        fairs (
          name,
          start_date,
          city,
          country_code
        )
      `)
      .eq('is_sent', false)
      .lte('remind_at', fiveMinutesFromNow.toISOString())
      .gte('remind_at', new Date(now.getTime() - 60 * 60 * 1000).toISOString()) // Not older than 1 hour
      .limit(100) as { data: Reminder[] | null, error: unknown }

    if (error) {
      throw error
    }

    if (!reminders || reminders.length === 0) {
      return new Response(
        JSON.stringify({ message: 'No pending reminders', count: 0 }),
        { headers: { 'Content-Type': 'application/json' } }
      )
    }

    const results = {
      total: reminders.length,
      sent: 0,
      failed: 0,
      skipped: 0,
      errors: [] as string[]
    }

    for (const reminder of reminders) {
      try {
        const profile = reminder.profiles
        const fair = reminder.fairs
        
        if (!profile || !fair) {
          results.skipped++
          continue
        }

        const notificationTitle = `Fuar Hatirlatmasi`
        const notificationBody = `${fair.name} fuari ${formatDate(fair.start_date)} tarihinde ${fair.city}'de basliyor!`

        let sent = false

        // Send push notification if enabled
        if (
          (reminder.reminder_type === 'push' || reminder.reminder_type === 'both') &&
          profile.notification_settings?.push_enabled
        ) {
          // Android FCM
          if (profile.fcm_token && FCM_SERVER_KEY) {
            const fcmSent = await sendFCMNotification(
              profile.fcm_token,
              notificationTitle,
              notificationBody,
              {
                fairId: reminder.fair_id.toString(),
                type: 'reminder'
              }
            )
            if (fcmSent) sent = true
          }

          // iOS APNs would go here
          // For now, we'll use a third-party service or Supabase's built-in push
          if (profile.apns_token) {
            // TODO: Implement APNs sending
            // This typically requires a separate service or Edge Function
          }
        }

        // Send email if enabled
        if (
          (reminder.reminder_type === 'email' || reminder.reminder_type === 'both') &&
          profile.notification_settings?.email_reminders
        ) {
          // Use Supabase's built-in email or a service like Resend
          // For now, we'll just log it
          console.log(`Would send email to user ${reminder.user_id} for fair ${fair.name}`)
          sent = true
        }

        // Mark reminder as sent
        if (sent) {
          await supabase
            .from('reminders')
            .update({
              is_sent: true,
              sent_at: new Date().toISOString()
            })
            .eq('id', reminder.id)
          
          results.sent++
        } else {
          results.skipped++
        }

      } catch (err) {
        results.failed++
        results.errors.push(`Reminder ${reminder.id}: ${err instanceof Error ? err.message : 'Unknown error'}`)
      }
    }

    return new Response(
      JSON.stringify({
        message: 'Reminders processed',
        results
      }),
      { headers: { 'Content-Type': 'application/json' } }
    )

  } catch (error) {
    console.error('Send reminders error:', error)
    return new Response(
      JSON.stringify({
        error: 'Failed to process reminders',
        message: error instanceof Error ? error.message : 'Unknown error'
      }),
      { status: 500, headers: { 'Content-Type': 'application/json' } }
    )
  }
})

// Helper: Send FCM notification
async function sendFCMNotification(
  token: string,
  title: string,
  body: string,
  data: Record<string, string>
): Promise<boolean> {
  if (!FCM_SERVER_KEY) return false

  try {
    const response = await fetch('https://fcm.googleapis.com/fcm/send', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `key=${FCM_SERVER_KEY}`
      },
      body: JSON.stringify({
        to: token,
        notification: {
          title,
          body,
          icon: 'ic_notification',
          click_action: 'FLUTTER_NOTIFICATION_CLICK'
        },
        data,
        priority: 'high'
      })
    })

    const result = await response.json()
    return result.success === 1
  } catch (error) {
    console.error('FCM error:', error)
    return false
  }
}

// Helper: Format date for Turkish locale
function formatDate(dateStr: string): string {
  const date = new Date(dateStr)
  const months = [
    'Ocak', 'Subat', 'Mart', 'Nisan', 'Mayis', 'Haziran',
    'Temmuz', 'Agustos', 'Eylul', 'Ekim', 'Kasim', 'Aralik'
  ]
  return `${date.getDate()} ${months[date.getMonth()]} ${date.getFullYear()}`
}
