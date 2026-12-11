-- Clean House Chatbot RAG: Fast Postgres Full-Text + Keyword Retrieval RPC
-- Retrieves ranked, approved chunks from services, packages, published FAQs, and published policies.

create or replace function public.search_knowledge_base(
  p_query text,
  p_limit integer default 8
)
returns table (
  source_type text,
  title text,
  content text,
  rank real
)
language sql
stable
security definer
set search_path = public
as $$
  with clean_q as (
    select
      trim(coalesce(p_query, '')) as raw_q,
      nullif(trim(coalesce(p_query, '')), '') as non_empty_q
  ),
  corpus as (
    select
      'service'::text as source_type,
      s.title as title,
      s.description || ' Duration: ' || s.duration_minutes || ' mins. Price: INR ' || (s.base_price_paise / 100)::text || '.' as content
    from public.services s
    where s.is_active = true

    union all

    select
      'package'::text as source_type,
      p.title as title,
      p.subtitle || ' Visits: ' || p.visit_count || '. Price: INR ' || (p.price_paise / 100)::text || '.' as content
    from public.packages p
    where p.is_active = true

    union all

    select
      'faq'::text as source_type,
      f.question as title,
      '[' || f.category || '] ' || f.answer as content
    from public.faqs f
    where f.is_published = true

    union all

    select
      'policy'::text as source_type,
      pol.title as title,
      pol.summary || ' ' || pol.content as content
    from public.policies pol
    where pol.is_published = true
  ),
  scored as (
    select
      c.source_type,
      c.title,
      c.content,
      (
        coalesce(
          ts_rank(
            to_tsvector('english', c.title || ' ' || c.content),
            websearch_to_tsquery('english', (select raw_q from clean_q))
          ),
          0
        )
        + case
            when (select non_empty_q from clean_q) is not null
             and (c.title ilike '%' || (select raw_q from clean_q) || '%'
               or c.content ilike '%' || (select raw_q from clean_q) || '%')
            then 0.5
            else 0
          end
      )::real as rank
    from corpus c
  )
  select
    s.source_type,
    s.title,
    s.content,
    s.rank
  from scored s
  order by s.rank desc, s.source_type asc
  limit greatest(1, least(coalesce(p_limit, 8), 15));
$$;

revoke all on function public.search_knowledge_base(text, integer) from public;
grant execute on function public.search_knowledge_base(text, integer) to anon, authenticated;
