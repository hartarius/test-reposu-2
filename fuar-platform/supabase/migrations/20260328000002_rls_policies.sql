-- ============================================
-- ROW LEVEL SECURITY POLICIES
-- Production-ready access control
-- ============================================

-- ============================================
-- PROFILES TABLE
-- ============================================

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Users can view their own profile
CREATE POLICY "profiles_select_own"
    ON profiles FOR SELECT
    TO authenticated
    USING ((SELECT auth.uid()) = id);

-- Users can update their own profile
CREATE POLICY "profiles_update_own"
    ON profiles FOR UPDATE
    TO authenticated
    USING ((SELECT auth.uid()) = id)
    WITH CHECK ((SELECT auth.uid()) = id);

-- Users can insert their own profile (fallback for manual creation)
CREATE POLICY "profiles_insert_own"
    ON profiles FOR INSERT
    TO authenticated
    WITH CHECK ((SELECT auth.uid()) = id);

-- ============================================
-- FAVORITES TABLE
-- ============================================

ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;

-- Users can view their own favorites
CREATE POLICY "favorites_select_own"
    ON favorites FOR SELECT
    TO authenticated
    USING ((SELECT auth.uid()) = user_id);

-- Users can insert their own favorites
CREATE POLICY "favorites_insert_own"
    ON favorites FOR INSERT
    TO authenticated
    WITH CHECK ((SELECT auth.uid()) = user_id);

-- Users can delete their own favorites
CREATE POLICY "favorites_delete_own"
    ON favorites FOR DELETE
    TO authenticated
    USING ((SELECT auth.uid()) = user_id);

-- Users can update their own favorites (notes)
CREATE POLICY "favorites_update_own"
    ON favorites FOR UPDATE
    TO authenticated
    USING ((SELECT auth.uid()) = user_id)
    WITH CHECK ((SELECT auth.uid()) = user_id);

-- ============================================
-- REMINDERS TABLE
-- ============================================

ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;

-- Users can view their own reminders
CREATE POLICY "reminders_select_own"
    ON reminders FOR SELECT
    TO authenticated
    USING ((SELECT auth.uid()) = user_id);

-- Users can insert their own reminders
CREATE POLICY "reminders_insert_own"
    ON reminders FOR INSERT
    TO authenticated
    WITH CHECK ((SELECT auth.uid()) = user_id);

-- Users can update their own reminders
CREATE POLICY "reminders_update_own"
    ON reminders FOR UPDATE
    TO authenticated
    USING ((SELECT auth.uid()) = user_id)
    WITH CHECK ((SELECT auth.uid()) = user_id);

-- Users can delete their own reminders
CREATE POLICY "reminders_delete_own"
    ON reminders FOR DELETE
    TO authenticated
    USING ((SELECT auth.uid()) = user_id);

-- ============================================
-- SEARCH HISTORY TABLE
-- ============================================

ALTER TABLE search_history ENABLE ROW LEVEL SECURITY;

-- Users can view their own search history
CREATE POLICY "search_history_select_own"
    ON search_history FOR SELECT
    TO authenticated
    USING ((SELECT auth.uid()) = user_id);

-- Users can insert their own searches
CREATE POLICY "search_history_insert_own"
    ON search_history FOR INSERT
    TO authenticated
    WITH CHECK ((SELECT auth.uid()) = user_id);

-- Users can delete their own search history
CREATE POLICY "search_history_delete_own"
    ON search_history FOR DELETE
    TO authenticated
    USING ((SELECT auth.uid()) = user_id);

-- ============================================
-- API USAGE TABLE
-- ============================================

ALTER TABLE api_usage ENABLE ROW LEVEL SECURITY;

-- Users can view their own usage
CREATE POLICY "api_usage_select_own"
    ON api_usage FOR SELECT
    TO authenticated
    USING ((SELECT auth.uid()) = user_id);

-- Service role can insert (via Edge Functions)
-- No policy needed - service role bypasses RLS

-- ============================================
-- FAIRS TABLE (Public Read)
-- ============================================

ALTER TABLE fairs ENABLE ROW LEVEL SECURITY;

-- Anyone can view active/completed fairs
CREATE POLICY "fairs_select_public"
    ON fairs FOR SELECT
    USING (status IN ('active', 'completed'));

-- Only service role can insert/update/delete
-- No policy needed - service role bypasses RLS

-- ============================================
-- FAIR FINGERPRINTS (Internal)
-- ============================================

ALTER TABLE fair_fingerprints ENABLE ROW LEVEL SECURITY;

-- Only service role can access
-- No public policies

-- ============================================
-- SCRAPER RUNS (Admin only)
-- ============================================

ALTER TABLE scraper_runs ENABLE ROW LEVEL SECURITY;

-- No public access - service role only

-- ============================================
-- COUNTRIES (Public Read)
-- ============================================

ALTER TABLE countries ENABLE ROW LEVEL SECURITY;

-- Anyone can view countries
CREATE POLICY "countries_select_public"
    ON countries FOR SELECT
    TO anon, authenticated
    USING (true);

-- ============================================
-- CATEGORIES (Public Read)
-- ============================================

ALTER TABLE categories ENABLE ROW LEVEL SECURITY;

-- Anyone can view categories
CREATE POLICY "categories_select_public"
    ON categories FOR SELECT
    TO anon, authenticated
    USING (true);

-- ============================================
-- HELPER FUNCTIONS FOR RLS
-- ============================================

-- Check if user has reached rate limit
CREATE OR REPLACE FUNCTION check_rate_limit(
    p_user_id UUID,
    p_endpoint TEXT,
    p_limit INTEGER,
    p_window_hours INTEGER DEFAULT 1
) RETURNS BOOLEAN AS $$
DECLARE
    usage_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO usage_count
    FROM api_usage
    WHERE user_id = p_user_id
      AND endpoint = p_endpoint
      AND created_at > NOW() - (p_window_hours || ' hours')::INTERVAL;
    
    RETURN usage_count < p_limit;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Get user's remaining API calls
CREATE OR REPLACE FUNCTION get_remaining_calls(
    p_user_id UUID,
    p_endpoint TEXT,
    p_limit INTEGER,
    p_window_hours INTEGER DEFAULT 1
) RETURNS INTEGER AS $$
DECLARE
    usage_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO usage_count
    FROM api_usage
    WHERE user_id = p_user_id
      AND endpoint = p_endpoint
      AND created_at > NOW() - (p_window_hours || ' hours')::INTERVAL;
    
    RETURN GREATEST(0, p_limit - usage_count);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
