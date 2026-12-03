import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY
let client

export function hasStoredSession() {
  try {
    // 沿用 SDK 的儲存鍵，讓現有登入紀錄可以繼續使用。
    const projectRef = new URL(supabaseUrl).hostname.split('.')[0]
    return Boolean(localStorage.getItem(`sb-${projectRef}-auth-token`))
  } catch {
    return false
  }
}

export function getSupabaseAuth() {
  client ??= createClient(supabaseUrl, supabaseAnonKey)
  return client.auth
}
