import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { config } from '../config/env';

export let supabase: SupabaseClient;

if (config.supabaseUrl && config.supabaseServiceRoleKey) {
  supabase = createClient(config.supabaseUrl, config.supabaseServiceRoleKey);
} else {
  // Fallback mock or uninitialized warning handle
  supabase = createClient('https://placeholder.supabase.co', 'placeholder_key');
}
