LOAD json;

create or replace table listings as
select
    row_number() over () as id,
    * from read_json_auto('/Users/DaN9/Downloads/data.jsonl');

select * from listings

describe listings

create or replace table products as
select
    listings.id,
    item_name[1].value AS item_name,
    brand[1].value as brand,
    color[1].value as color,
    cast(item_weight[1].value as double) as weight,
    material[1].value as material,
    model_name[1].value as model_name,
    model_number[1].value as model_number,
    product_type[1].value as product_type,
    model_year[1].value as model_year,
    color_code[1] as color_code,
    cast(item_dimensions.height.normalized_value.value as double) as height,
    cast(item_dimensions.length.normalized_value.value as double) as length,
    cast(item_dimensions.width.normalized_value.value as double) as width,
    item_shape[1].value as item_shape,
    product_description[1].value as description,
    finish_type[1].value as finish_type
from listings

select * from products
limit 10

-- schema validation
select
    column_name,
    data_type,
    is_nullable
from information_schema.columns
where table_name = 'products'

-- null checks
select
    count(*) as total_products,
    sum(case when height is null or width is null then 1 else 0 end) as missing_dimensions_count,
    (missing_dimensions_count / total_products) * 100 as missing_dimenstions_percentage
from products

-- duplicate checks
select
    model_number,
    count(*) as duplicates
from products
group by model_number
having count(*) > 1

create or replace table product_features as
select
    id,
    unnest(bullet_point).value as text
from listings
where bullet_point is not null

select * from product_features
limit 10

-- top 10 most diverse brands
select
    brand,
    count(distinct product_type) as categories_present_in,
    rank() over (
        order by categories_present_in desc
    ) as versatility_rank
from products
where brand is not null
group by brand
order by versatility_rank
limit 10

-- top 10 product types by the number of items
select
    product_type,
    count(*) as item_count,
    cast((item_count / sum(item_count) over ()) * 100 as decimal(5,2)) as percentage
from products
where product_type is not null
group by product_type
order by item_count desc
limit 10
