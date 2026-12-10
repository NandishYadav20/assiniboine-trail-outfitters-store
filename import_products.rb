require "csv"

dir = Rails.root.join("ato-product-images")

# Hide the old generated products (some have orders, so they are not deleted)
Product.update_all(active: false)

CSV.foreach(dir.join("products.csv"), headers: true) do |row|
  category = Category.find_or_create_by!(name: row["category"])

  product = Product.find_or_initialize_by(sku: row["sku"])
  product.assign_attributes(
    name: row["name"],
    category: category,
    price: row["price"],
    stock_quantity: row["stock"],
    description: row["description"],
    active: true
  )
  product.save!

  unless product.image.attached?
    File.open(dir.join(row["image_file"])) do |file|
      product.image.attach(io: file, filename: row["image_file"], content_type: "image/png")
    end
  end

  puts "#{product.sku} #{product.name} (#{product.image.attached? ? 'image ok' : 'NO IMAGE'})"
end

puts "Active products: #{Product.where(active: true).count}"
puts "Active categories: #{Category.count}"
