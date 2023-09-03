json.extract! listing, :id, :title, :description, :price, :is_sold, :is_published, :created_at, :updated_at
json.url listing_url(listing, format: :json)
