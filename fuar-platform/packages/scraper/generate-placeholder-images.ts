import { writeFileSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

interface FairImage {
  slug: string;
  name: string;
  color1: string;
  color2: string;
  icon: string;
}

// Her fuar için renk teması ve ikon
const fairImages: FairImage[] = [
  {
    slug: 'hannover-messe-2026',
    name: 'HANNOVER MESSE',
    color1: '#0066CC',
    color2: '#004C99',
    icon: '⚙️',
  },
  {
    slug: 'ifat-munich-2026',
    name: 'IFAT Munich',
    color1: '#00A651',
    color2: '#007A3D',
    icon: '♻️',
  },
  {
    slug: 'medica-2026',
    name: 'MEDICA',
    color1: '#E30613',
    color2: '#B3050F',
    icon: '⚕️',
  },
  {
    slug: 'anuga-2027',
    name: 'Anuga',
    color1: '#FF6B35',
    color2: '#E55527',
    icon: '🍽️',
  },
  {
    slug: 'bauma-2028',
    name: 'bauma',
    color1: '#FFD700',
    color2: '#FFC700',
    icon: '🏗️',
  },
];

function generateSVG(fair: FairImage): string {
  return `<svg width="1200" height="675" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="grad-${fair.slug}" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" style="stop-color:${fair.color1};stop-opacity:1" />
      <stop offset="100%" style="stop-color:${fair.color2};stop-opacity:1" />
    </linearGradient>
    <filter id="shadow">
      <feDropShadow dx="0" dy="4" stdDeviation="8" flood-opacity="0.3"/>
    </filter>
  </defs>
  
  <!-- Background gradient -->
  <rect width="1200" height="675" fill="url(#grad-${fair.slug})"/>
  
  <!-- Pattern overlay -->
  <circle cx="200" cy="150" r="100" fill="white" opacity="0.05"/>
  <circle cx="900" cy="500" r="150" fill="white" opacity="0.05"/>
  <circle cx="1100" cy="200" r="80" fill="white" opacity="0.05"/>
  
  <!-- Icon background -->
  <circle cx="600" cy="280" r="80" fill="white" opacity="0.15" filter="url(#shadow)"/>
  
  <!-- Icon (emoji as text) -->
  <text x="600" y="320" font-size="80" text-anchor="middle" fill="white" opacity="0.9">${fair.icon}</text>
  
  <!-- Fair name -->
  <text x="600" y="450" font-size="72" font-weight="bold" text-anchor="middle" fill="white" filter="url(#shadow)" font-family="Arial, sans-serif">
    ${fair.name}
  </text>
  
  <!-- Subtitle -->
  <text x="600" y="510" font-size="32" text-anchor="middle" fill="white" opacity="0.9" font-family="Arial, sans-serif">
    International Trade Fair
  </text>
</svg>`;
}

async function main() {
  console.log('🎨 Placeholder görseller oluşturuluyor...\n');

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

  for (const fair of fairImages) {
    const svgContent = generateSVG(fair);
    const outputPath = join(outputDir, `${fair.slug}.svg`);

    writeFileSync(outputPath, svgContent);
    console.log(`✅ ${fair.name} görseli oluşturuldu: ${fair.slug}.svg`);
  }

  console.log('\n✅ Tüm placeholder görseller oluşturuldu!');
  console.log(
    '\nℹ️  Gerçek görseller için Gemini API quota resetlenince (24 saat sonra) tekrar dene.'
  );
}

main();
