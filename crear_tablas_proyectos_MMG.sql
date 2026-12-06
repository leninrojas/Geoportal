-- =============================================================================
-- Proyectos › MMG › CP y CEX  (tablas PostGIS en Supabase)
-- Ejecutar en Supabase › SQL Editor. Cada capa del geoportal = una tabla <prefijo>_<id>.
-- IMPORTANTE: el geoportal consulta con la función rpc limites_bbox(p_tabla, ...), igual que las demás capas.
-- Si esa función solo acepta tablas de una lista, agrega estos nombres a esa lista (copia lo que hiciste
-- para pasivos_mineros u otra capa). Antes de crear nada, revisa una tabla existente:
--   select column_name, data_type from information_schema.columns where table_name = 'pasivos_mineros';
-- y agrega las mismas columnas (p. ej. nombre, fuente, updated_at) si limites_bbox las usa.
-- =============================================================================
create extension if not exists postgis;

do $$
declare t text;
begin
  foreach t in array array[
    'mmg_cpcex_area_efectiva','mmg_cpcex_aiad','mmg_cpcex_aiai',
    'mmg_cpcex_propiedad_superficial','mmg_cpcex_bofedales','mmg_cpcex_lagunas','mmg_cpcex_rios_quebradas']
  loop
    execute format('create table if not exists public.%I (
        id         text primary key,
        nombre     text,
        fuente     text,
        updated_at timestamptz default now(),
        geom       geometry(Geometry, 4326)
      )', t);
    execute format('create index if not exists %I on public.%I using gist (geom)', t || '_gix', t);
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "lectura_%s" on public.%I', t, t);
    execute format('create policy "lectura_%s" on public.%I for select to anon, authenticated using (true)', t, t);
    execute format('grant select on public.%I to anon, authenticated', t);
  end loop;
end $$;

-- Para subir los datos desde ArcMap con sync_gdb_to_supabase.py, agrega a la lista CAPAS del script:
--   ("Area_Efectiva",          "mmg_cpcex_area_efectiva",         "ID"),
--   ("AIAD",                   "mmg_cpcex_aiad",                  "ID"),
--   ("AIAI",                   "mmg_cpcex_aiai",                  "ID"),
--   ("Propiedad_Superficial",  "mmg_cpcex_propiedad_superficial", "ID"),
--   ("Bofedales",              "mmg_cpcex_bofedales",             "ID"),
--   ("Lagunas",                "mmg_cpcex_lagunas",               "ID"),
--   ("Rios_Quebradas",         "mmg_cpcex_rios_quebradas",        "ID"),
-- (los nombres de la izquierda son los feature classes de tu GDB; ajústalos a como se llamen).
