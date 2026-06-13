-- Fail if any heritage site row is missing a site_id
SELECT site_id
FROM {{ ref('stg_sites') }}
WHERE site_id IS NULL
