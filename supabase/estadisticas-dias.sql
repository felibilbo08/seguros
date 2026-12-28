-- Estadísticas día por día, para el gráfico del panel (solo el administrador ve datos).
-- dias = null -> desde siempre; prod = null -> todos los productores
create or replace function estadisticas_dias(dias int default null, prod text default null)
returns table (dia date, personas bigint, acciones bigint)
language sql stable security definer set search_path = public as $$
  select (e.creado at time zone 'America/Argentina/Buenos_Aires')::date,
    count(distinct e.disp) filter (where e.tipo = 'abrir'),
    count(*) filter (where e.tipo <> 'abrir')
  from eventos e
  where es_super() and e.productor <> '_todos'
    and (prod is null or e.productor = prod)
    and (dias is null or e.creado >= now() - make_interval(days => dias))
  group by 1
  order by 1
$$;
