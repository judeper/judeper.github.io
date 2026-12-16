import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

const cfToken = (process.env.CLOUDFLARE_WEB_ANALYTICS_TOKEN || '').trim();
const headTags = cfToken
  ? [
      {
        tag: 'script',
        attrs: {
          type: 'module',
          src: 'https://static.cloudflareinsights.com/beacon.min.js',
          'data-cf-beacon': JSON.stringify({ token: cfToken }),
        },
      },
    ]
  : [];

export default defineConfig({
  site: 'https://judeper.github.io',
  trailingSlash: 'always',
  integrations: [
    starlight({
      title: 'Project Trailwright',
      description:
        'US FSI AI governance controls and lab-validated patterns for Microsoft 365 Copilot, Microsoft 365 Copilot Cowork, Copilot Studio Agents, and Microsoft Agent 365.',
      disable404Route: true,
      pagefind: true,
      head: headTags,
      customCss: ['./src/styles/trailwright.css'],
      components: {
        Footer: './src/components/TrailwrightFooter.astro',
      },
      sidebar: [
        {
          label: 'Foundation',
          items: [{ autogenerate: { directory: 'foundation' } }],
        },
        {
          label: 'Agents',
          items: [{ autogenerate: { directory: 'agents' } }],
        },
        {
          label: 'Workplace',
          items: [{ autogenerate: { directory: 'workplace' } }],
        },
        {
          label: 'Solutions',
          items: [{ autogenerate: { directory: 'solutions' } }],
        },
        {
          label: 'Weekly Updates',
          items: [{ autogenerate: { directory: 'updates' } }],
        },
        {
          label: 'Retired & Scope',
          items: [{ autogenerate: { directory: 'retired' } }],
        },
      ],
    }),
  ],
});
