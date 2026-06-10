-- Extended student profiles + role column for admin queries

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS age integer
    CHECK (age IS NULL OR (age >= 5 AND age <= 120)),
  ADD COLUMN IF NOT EXISTS address text,
  ADD COLUMN IF NOT EXISTS phone text,
  ADD COLUMN IF NOT EXISTS gender text
    CHECK (
      gender IS NULL
      OR gender IN ('male', 'female', 'other', 'prefer_not_to_say')
    ),
  ADD COLUMN IF NOT EXISTS role public.user_role NOT NULL DEFAULT 'student',
  ADD COLUMN IF NOT EXISTS profile_completed boolean NOT NULL DEFAULT false;

-- Sync admin role from auth metadata for existing accounts
UPDATE public.profiles p
SET role = 'admin'::public.user_role,
    profile_completed = true
FROM auth.users u
WHERE p.id = u.id
  AND COALESCE(u.raw_app_meta_data ->> 'role', 'student') = 'admin';

-- Existing students with a name are treated as profile-complete
UPDATE public.profiles
SET profile_completed = true
WHERE role = 'student'::public.user_role
  AND full_name IS NOT NULL
  AND btrim(full_name) <> '';

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_role public.user_role;
BEGIN
  v_role := COALESCE(
    NULLIF(NEW.raw_app_meta_data ->> 'role', '')::public.user_role,
    'student'::public.user_role
  );

  INSERT INTO public.profiles (
    id,
    email,
    full_name,
    locale,
    role,
    profile_completed
  )
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data ->> 'full_name', ''),
    COALESCE(NEW.raw_user_meta_data ->> 'locale', 'ar'),
    v_role,
    v_role = 'admin'::public.user_role
  );
  RETURN NEW;
END;
$$;
