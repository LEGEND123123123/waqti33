import supabase from './supabaseClient';

export async function transferTime(fromUser: string, toUser: string, amount: number, ref?: string) {
  const { data, error } = await supabase.rpc('transfer_time', { from_user: fromUser, to_user: toUser, amount, ref });
  if (error) throw error;
  return data;
}
