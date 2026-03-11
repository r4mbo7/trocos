# Create default categories
categories = [
  "Development",
  "Design",
  "Marketing",
  "Writing",
  "Translation",
  "Photography",
  "Video",
  "Music",
  "Teaching",
  "Consulting",
  "Project Management",
  "Other"
]

categories.each_with_index do |name, index|
  Category.find_or_create_by!(name: name) do |category|
    category.position = index
  end
end

puts "Created #{Category.count} categories"

# Ensure Installation singleton exists
Installation.instance
puts "Installation settings initialized"
