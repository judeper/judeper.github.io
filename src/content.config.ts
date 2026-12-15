import { defineCollection } from 'astro:content';
import { z } from 'astro/zod';
import { docsLoader } from '@astrojs/starlight/loaders';
import { docsSchema } from '@astrojs/starlight/schema';

const governedSurfaceEnum = z.enum([
  'microsoft-365-copilot',
  'microsoft-365-copilot-cowork',
  'copilot-studio-agents',
  'microsoft-agent-365',
]);

const azureDependencyEnum = z.enum([
  'saas-only',
  'microsoft-managed',
  'azure-supporting-service',
]);

const necessityEnum = z.enum(['required', 'optional-pattern']);

const obligationTierEnum = z.enum([
  'legally-required',
  'supervisory-guidance',
  'trailwright-implementation-choice',
]);

const legalStatusEnum = z.enum([
  'statute',
  'binding-rule',
  'supervisory-guidance',
  'examiner-resource',
  'proposal',
  'model-bulletin-state-adoption',
  'withdrawn-guidance',
  'rfi',
  'informational',
]);

export const collections = {
  docs: defineCollection({
    loader: docsLoader(),
    schema: docsSchema({
      extend: z.object({
        page_kind: z
          .enum(['hub', 'control', 'guide', 'regulatory', 'assessment', 'roadmap', 'retired'])
          .default('hub'),
        cutoff_date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).default('2026-12-13'),
        last_reviewed: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).default('2026-12-13'),
        surfaces: z.array(governedSurfaceEnum).optional(),
        azure_dependency: azureDependencyEnum.optional(),
        necessity: necessityEnum.optional(),
        obligation_tiers: z.array(obligationTierEnum).optional(),
        legal_status: legalStatusEnum.optional(),
        claim_bearing: z.boolean().optional(),
        evidence_ids: z.array(z.string().min(1)).optional(),
      }),
    }),
  }),
};
