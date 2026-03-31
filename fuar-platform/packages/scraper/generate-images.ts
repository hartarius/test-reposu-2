import { writeFileSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';
import dotenv from 'dotenv';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

// Load environment variables
dotenv.config();

const GOOGLE_AI_API_KEY = process.env.GOOGLE_AI_API_KEY;

if (!GOOGLE_AI_API_KEY) {
  console.error('❌ GOOGLE_AI_API_KEY bulunamadı! .env dosyasını kontrol et.');
  process.exit(1);
}

interface ImagePrompt {
  slug: string;
  name: string;
  prompt: string;
}

// Fuar görselleri için prompt'lar
const fairImagePrompts: ImagePrompt[] = [
  {
    slug: 'hannover-messe-2026',
    name: 'HANNOVER MESSE 2026',
    prompt: 'Professional trade fair exhibition hall for industrial technology, robotic arms, modern machinery, automation equipment, large exhibition space with blue and white theme, professional photography, high quality, 16:9 aspect ratio',
  },
  {
    slug: 'ifat-munich-2026',
    name: 'IFAT Munich 2026',
    prompt: 'Modern environmental technology trade fair, water treatment systems, recycling equipment, sustainable technology exhibition, green and blue theme, professional booth design, 16:9 aspect ratio',
  },
  {
    slug: 'medica-2026',
    name: 'MEDICA 2026',
    prompt: 'Medical technology exhibition hall, modern healthcare equipment, medical devices, hospital technology, white and blue clinical environment, professional medical fair, 16:9 aspect ratio',
  },
  {
    slug: 'anuga-2027',
    name: 'Anuga 2027',
    prompt: 'Food and beverage trade fair, gourmet food displays, international cuisine, elegant food presentation, colorful fresh produce, modern catering equipment, professional food exhibition, 16:9 aspect ratio',
  },
  {
    slug: 'bauma-2028',
    name: 'bauma 2028',
    prompt: 'Construction machinery exhibition, heavy equipment, yellow excavators and cranes, large construction vehicles, industrial outdoor exhibition ground, professional construction fair, 16:9 aspect ratio',
  },
];

async function generateImage(prompt: string, outputPath: string) {
  try {
    console.log(`📸 Görsel oluşturuluyor: ${outputPath}`);

    // Nano Banana 2 (gemini-3.1-flash-image-preview) kullanarak görsel oluştur
    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-image-preview:generateContent?key=${GOOGLE_AI_API_KEY}`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          contents: [
            {
              parts: [
                {
                  text: prompt,
                },
              ],
            },
          ],
          generationConfig: {
            temperature: 0.8,
            topP: 0.95,
            topK: 64,
          },
        }),
      }
    );

    if (!response.ok) {
      const errorText = await response.text();
      throw new Error(`API hatası: ${response.status} - ${errorText}`);
    }

    const data = await response.json();

    if (
      data.candidates &&
      data.candidates.length > 0 &&
      data.candidates[0].content.parts.length > 0
    ) {
      const inlineData = data.candidates[0].content.parts[0].inlineData;

      if (inlineData && inlineData.data) {
        // Base64 image'i decode et ve kaydet
        const buffer = Buffer.from(inlineData.data, 'base64');
        writeFileSync(outputPath, buffer);
        console.log(`✅ Görsel kaydedildi: ${outputPath}`);
      } else {
        console.error('❌ Image data bulunamadı:', data.candidates[0].content);
      }
    } else {
      console.error('❌ Görsel oluşturulamadı:', data);
    }
  } catch (error) {
    console.error(`❌ Hata (${outputPath}):`, error);
  }
}

async function main() {
  console.log('🎨 Fuar görselleri oluşturuluyor...\n');

  const outputDir = join(
    __dirname,
    '..',
    '..',
    'apps',
    'android',
    'assets',
    'images',
    'fairs'
  );

  for (const fairPrompt of fairImagePrompts) {
    const outputPath = join(outputDir, `${fairPrompt.slug}.png`);
    console.log(`\n📌 ${fairPrompt.name}`);
    await generateImage(fairPrompt.prompt, outputPath);

    // Rate limiting - API limitlerini aşmamak için bekleme
    await new Promise((resolve) => setTimeout(resolve, 2000));
  }

  console.log('\n✅ Tüm görseller oluşturuldu!');
}

main();
