# Creates a demo user (user@example.com / password123) and a few tags.
# Safe to run more than once.
User.find_or_create_by!(email: "user@example.com") do |user|
  user.password = "password123"
  user.name = "Demo user"
end

%w[tag1 tag2 tag3 tag4].each do |name|
  Tag.find_or_create_by!(name:)
end
