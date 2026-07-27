import axios from 'axios';
import { config } from '../config/env';

export interface ExtractedJobData {
  company_name: string;
  role_title: string;
  eligible_batches: number[];
  eligible_degrees: string[];
  required_skills: string[];
  apply_url: string;
  summary_bullets: string[];
}

export async function extractJobFromRssItem(
  title: string,
  content: string,
  link: string
): Promise<ExtractedJobData> {
  const prompt = `You are a job posting parser. Analyze the following RSS item for a fresher software/engineering job and extract structured metadata.

Title: ${title}
Content Snippet: ${content.substring(0, 1500)}
Link: ${link}

Respond ONLY with a raw JSON object containing these exact fields:
{
  "company_name": "string (name of hiring company)",
  "role_title": "string (e.g. Software Engineer Intern / Graduate Engineer)",
  "eligible_batches": [2024, 2025, 2026],
  "eligible_degrees": ["B.E.", "B.Tech", "B.Sc", "M.Tech", "MCA"],
  "required_skills": ["Java", "Python", "SQL", "React", "Data Structures"],
  "apply_url": "string (direct application URL or job link)",
  "summary_bullets": ["string point 1", "string point 2", "string point 3"]
}`;

  try {
    if (config.openRouterApiKey && config.openRouterApiKey !== 'mock_openrouter_key') {
      const response = await axios.post(
        'https://openrouter.ai/api/v1/chat/completions',
        {
          model: 'openai/gpt-4o-mini',
          messages: [
            {
              role: 'system',
              content: 'You extract job details in structured JSON format.',
            },
            {
              role: 'user',
              content: prompt,
            },
          ],
          response_format: { type: 'json_object' },
          temperature: 0.2,
        },
        {
          headers: {
            Authorization: `Bearer ${config.openRouterApiKey}`,
            'Content-Type': 'application/json',
            'HTTP-Referer': 'https://careercraft.ai',
            'X-Title': 'CareerCraft Job Hunter Agent',
          },
          timeout: 15000,
        }
      );

      const rawJson = response.data.choices[0].message.content;
      const parsed = JSON.parse(rawJson) as ExtractedJobData;
      return {
        company_name: parsed.company_name || extractFallbackCompany(title),
        role_title: parsed.role_title || title,
        eligible_batches: Array.isArray(parsed.eligible_batches) ? parsed.eligible_batches : [2025, 2026],
        eligible_degrees: Array.isArray(parsed.eligible_degrees) ? parsed.eligible_degrees : ['B.E.', 'B.Tech'],
        required_skills: Array.isArray(parsed.required_skills) ? parsed.required_skills : ['Problem Solving', 'Data Structures', 'Algorithms'],
        apply_url: parsed.apply_url || link,
        summary_bullets: Array.isArray(parsed.summary_bullets) ? parsed.summary_bullets : ['Full-time hiring opportunity', 'Technical assessment required', 'Competitive fresher stipend/package'],
      };
    }
  } catch (err) {
    console.warn('[OpenRouter] Extraction fallback used due to API error:', (err as Error).message);
  }

  // Fallback extraction when API key is mock or unavailable
  return {
    company_name: extractFallbackCompany(title),
    role_title: title.split('Recruitment')[0].split('Off Campus')[0].trim() || title,
    eligible_batches: extractFallbackBatches(title + ' ' + content),
    eligible_degrees: ['B.E.', 'B.Tech', 'M.Tech', 'MCA'],
    required_skills: extractFallbackSkills(title + ' ' + content),
    apply_url: link,
    summary_bullets: [
      'Opportunity from tech hiring portal feed.',
      'Check eligibility and required tech stack.',
      'Apply directly on official company portal.',
    ],
  };
}

export async function generateWhatToGrindNotes(
  roleTitle: string,
  companyName: string,
  matchedSkills: string[],
  missingSkills: string[]
): Promise<string[]> {
  if (missingSkills.length === 0) {
    return [
      `Review core CS fundamentals & system design principles for ${roleTitle} at ${companyName}.`,
      `Practice past interview questions for ${companyName} on LeetCode/GeeksforGeeks.`,
      `Tailor your resume highlighting your matched skills (${matchedSkills.slice(0, 3).join(', ')}).`,
    ];
  }

  const prompt = `You are a career mentor. A fresher candidate is applying for "${roleTitle}" at "${companyName}".
Matched Skills: ${matchedSkills.join(', ')}
Missing Skills: ${missingSkills.join(', ')}

Generate 3 short, hyper-actionable technical preparation ("What to Grind") notes focusing on the missing skills, DSA patterns, and project additions to bridge the gap before applying.

Respond ONLY with a raw JSON object containing:
{
  "notes": ["note 1", "note 2", "note 3"]
}`;

  try {
    if (config.openRouterApiKey && config.openRouterApiKey !== 'mock_openrouter_key') {
      const response = await axios.post(
        'https://openrouter.ai/api/v1/chat/completions',
        {
          model: 'openai/gpt-4o-mini',
          messages: [
            {
              role: 'system',
              content: 'You provide actionable technical prep checklists in JSON.',
            },
            {
              role: 'user',
              content: prompt,
            },
          ],
          response_format: { type: 'json_object' },
          temperature: 0.4,
        },
        {
          headers: {
            Authorization: `Bearer ${config.openRouterApiKey}`,
            'Content-Type': 'application/json',
            'HTTP-Referer': 'https://careercraft.ai',
            'X-Title': 'CareerCraft Job Hunter Agent',
          },
          timeout: 15000,
        }
      );

      const rawJson = response.data.choices[0].message.content;
      const parsed = JSON.parse(rawJson);
      if (Array.isArray(parsed.notes) && parsed.notes.length > 0) {
        return parsed.notes.slice(0, 3);
      }
    }
  } catch (err) {
    console.warn('[OpenRouter] Note generation fallback used:', (err as Error).message);
  }

  return [
    `Grind core missing skills: ${missingSkills.join(', ')} with targeted code challenges.`,
    `Build a mini project demonstrating hands-on experience with ${missingSkills[0] || 'required tech stack'}.`,
    `Revise common DSA patterns (Sliding Window, Two Pointers, Graphs) for tech screening assessments.`,
  ];
}

// Fallback parsing helpers
function extractFallbackCompany(title: string): string {
  const parts = title.split('|')[0].split('-')[0].split(' Recruitment')[0].trim();
  return parts.length > 0 ? parts : 'Tech Company';
}

function extractFallbackBatches(text: string): number[] {
  const years = [2023, 2024, 2025, 2026, 2027];
  const found = years.filter((y) => text.includes(y.toString()));
  return found.length > 0 ? found : [2025, 2026];
}

function extractFallbackSkills(text: string): string[] {
  const common = ['Java', 'Python', 'C++', 'JavaScript', 'React', 'Node.js', 'SQL', 'AWS', 'Flutter', 'Data Structures'];
  const found = common.filter((s) => text.toLowerCase().includes(s.toLowerCase()));
  return found.length > 0 ? found : ['Java', 'SQL', 'Data Structures'];
}
