namespace :store do
  # Feature 1.7: scrape books.toscrape.com (a practice site made for scraping)
  desc "Scrape products and categories from books.toscrape.com"
  task scrape_books: :environment do
    require "open-uri"
    require "nokogiri"
    require "digest"
    require "bigdecimal/util"

    sources = {
      "Mystery" => "https://books.toscrape.com/catalogue/category/books/mystery_3/index.html",
      "Historical Fiction" => "https://books.toscrape.com/catalogue/category/books/historical-fiction_4/index.html",
      "Fantasy" => "https://books.toscrape.com/catalogue/category/books/fantasy_19/index.html",
      "Poetry" => "https://books.toscrape.com/catalogue/category/books/poetry_23/index.html"
    }

    count = 0
    sources.each do |name, start_url|
      category = Category.find_or_create_by!(name: name) { |c| c.description = "Books imported from books.toscrape.com." }
      url = start_url
      while url
        doc = Nokogiri::HTML(URI.open(url))
        doc.css("article.product_pod").each do |node|
          link = node.at_css("h3 a")
          sku = "BTS-#{Digest::MD5.hexdigest(link['href'])[0, 8].upcase}"
          next if Product.exists?(sku: sku)

          Product.create!(
            name: link["title"],
            sku: sku,
            category: category,
            price: node.at_css("p.price_color").text.gsub(/[^\d.]/, "").to_d,
            stock_quantity: rand(5..30),
            description: "Imported from books.toscrape.com.",
            active: true
          )
          count += 1
        end
        next_link = doc.at_css("li.next a")
        url = next_link ? URI.join(url, next_link["href"]).to_s : nil
      end
    end
    puts "Imported #{count} products from books.toscrape.com"
  end

  # Feature 1.8: import from a public API (fakestoreapi.com), not Faker and not the scraped data
  desc "Import products and categories from fakestoreapi.com"
  task import_api: :environment do
    require "open-uri"
    require "json"
    require "bigdecimal/util"

    items = JSON.parse(URI.open("https://fakestoreapi.com/products").read)
    items.each do |item|
      category = Category.find_or_create_by!(name: item["category"].split.map(&:capitalize).join(" ")) do |c|
        c.description = "Imported from fakestoreapi.com."
      end
      sku = "FSA-#{item['id']}"
      next if Product.exists?(sku: sku)

      product = Product.create!(
        name: item["title"],
        sku: sku,
        category: category,
        price: item["price"].to_s.to_d,
        stock_quantity: rand(5..30),
        description: item["description"],
        active: true
      )
      begin
        product.image.attach(io: URI.open(item["image"]), filename: File.basename(item["image"]))
      rescue StandardError => e
        puts "  image skipped for #{product.name}: #{e.message}"
      end
    end
    puts "Imported #{items.size} products from fakestoreapi.com"
  end
end
