do $$
begin
    if not exists (select 1 from pg_constraint where conname = 'uq_dim_time_code') then
        alter table dim_time add constraint uq_dim_time_code unique (code);
    end if;

    drop table if exists fact_purchases;
    drop sequence if exists seq_fact_purchases;

    create sequence seq_fact_purchases;

    create table fact_purchases (
        id          bigint primary key default nextval('seq_fact_purchases'),
        product_id  integer not null references dim_products (id),
        range_id    integer not null references dim_ranges (id),
        categ_id    integer not null references dim_categs (id),
        vendor_id   integer not null references dim_vendors (id),
        quantity    numeric(18,3) not null default 0,
        amount      numeric(18,2) not null default 0,
        date_insert timestamp not null default now(),
        time_code   integer not null references dim_time (code)
    );

    create index if not exists ix_fact_purchases_product on fact_purchases (product_id);
    create index if not exists ix_fact_purchases_range on fact_purchases (range_id);
    create index if not exists ix_fact_purchases_categ on fact_purchases (categ_id);
    create index if not exists ix_fact_purchases_vendor on fact_purchases (vendor_id);
    create index if not exists ix_fact_purchases_time on fact_purchases (time_code);
end $$;
