-- ============================================================
-- FITUR HAPUS AKUN (WAJIB KEBIJAKAN GOOGLE PLAY STORE)
-- Jalankan di: Supabase Dashboard -> SQL Editor -> New Query
-- ============================================================
-- Fungsi RPC aman (SECURITY DEFINER) agar pengguna yang sedang login
-- dapat menghapus akun miliknya sendiri (auth.users + seluruh data terkait)
-- tanpa memerlukan service_role key di aplikasi klien.

CREATE OR REPLACE FUNCTION public.washora_delete_my_account()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_shop_ids UUID[];
  v_shop_ids_text TEXT[];
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Tidak terautentikasi. Silakan login terlebih dahulu.';
  END IF;

  -- Kumpulkan outlet milik pengguna (jika akun Mitra)
  SELECT COALESCE(array_agg(id), ARRAY[]::UUID[])
  INTO v_shop_ids
  FROM public.shops
  WHERE owner_id = v_uid;

  SELECT COALESCE(array_agg(id::TEXT), ARRAY[]::TEXT[])
  INTO v_shop_ids_text
  FROM unnest(v_shop_ids) AS id;

  -- 1. Bersihkan tabel klaim kerusakan (FK tidak menggunakan ON DELETE CASCADE)
  IF to_regclass('public.damage_claims') IS NOT NULL THEN
    EXECUTE
      'DELETE FROM public.damage_claims
       WHERE user_id = $1
          OR order_id IN (SELECT id FROM public.orders WHERE user_id = $1)
          OR shop_id = ANY($2)'
    USING v_uid, v_shop_ids_text;
  END IF;

  -- 2. Bersihkan data saldo/komisi outlet milik Mitra (jika ada)
  IF array_length(v_shop_ids_text, 1) IS NOT NULL THEN
    IF to_regclass('public.wallet_topups') IS NOT NULL THEN
      EXECUTE
        'DELETE FROM public.wallet_topups
         WHERE owner_id = $1 OR shop_id = ANY($2)'
      USING v_uid, v_shop_ids_text;
    END IF;

    IF to_regclass('public.wallet_ledger') IS NOT NULL THEN
      EXECUTE
        'DELETE FROM public.wallet_ledger WHERE shop_id = ANY($1)'
      USING v_shop_ids_text;
    END IF;

    IF to_regclass('public.shop_wallets') IS NOT NULL THEN
      EXECUTE
        'DELETE FROM public.shop_wallets WHERE shop_id = ANY($1)'
      USING v_shop_ids_text;
    END IF;

    -- Hapus outlet milik Mitra (promos & data anak akan terhapus via CASCADE)
    DELETE FROM public.shops WHERE id = ANY(v_shop_ids);
  END IF;

  -- 3. Hapus akun dari auth.users
  --    Tabel public.users, orders, reviews, notifications, chats,
  --    fcm_tokens, subscriptions, dll. otomatis ikut terhapus (ON DELETE CASCADE).
  DELETE FROM auth.users WHERE id = v_uid;
END;
$$;

REVOKE ALL ON FUNCTION public.washora_delete_my_account() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.washora_delete_my_account() FROM anon;
GRANT EXECUTE ON FUNCTION public.washora_delete_my_account() TO authenticated;
