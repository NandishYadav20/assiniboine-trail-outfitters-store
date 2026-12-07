Page.find_or_create_by!(slug: "about") do |p|
  p.title = "About Assiniboine Trail Outfitters"
  p.body = "Assiniboine Trail Outfitters has equipped Winnipeg adventurers since 1997. We carry outdoor clothing and equipment for hiking, camping and winter sports.\n\nVisit our store in Osborne Village, or shop online any time."
end

Page.find_or_create_by!(slug: "contact") do |p|
  p.title = "Contact Us"
  p.body = "Store: Osborne Village, Winnipeg, Manitoba\nPhone: 431-000-0000\nEmail: info@assiniboine.test"
end
