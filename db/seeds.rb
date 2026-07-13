colors = %w[#14b8a6 #06b6d4 #8b5cf6 #ec4899 #f59e0b #10b981 #3b82f6 #ef4444]

alice = User.find_or_create_by!(email: 'alice@example.com') do |u|
  u.name = 'Alice'
  u.username = 'alice'
  u.password = 'password'
  u.avatar_color = colors[0]
end

bob = User.find_or_create_by!(email: 'bob@example.com') do |u|
  u.name = 'Bob'
  u.username = 'bob'
  u.password = 'password'
  u.avatar_color = colors[1]
end

charlie = User.find_or_create_by!(email: 'charlie@example.com') do |u|
  u.name = 'Charlie'
  u.username = 'charlie'
  u.password = 'password'
  u.avatar_color = colors[2]
end

general = Channel.find_or_create_by!(name: 'general') do |c|
  c.description = 'General discussion'
  c.is_private = false
  c.created_by_id = alice.id
end

random = Channel.find_or_create_by!(name: 'random') do |c|
  c.description = 'Random stuff'
  c.is_private = false
  c.created_by_id = alice.id
end

[alice, bob, charlie].each do |user|
  general.users << user unless general.users.include?(user)
end

[alice, bob].each do |user|
  random.users << user unless random.users.include?(user)
end

puts "Seeded #{User.count} users, #{Channel.count} channels"
