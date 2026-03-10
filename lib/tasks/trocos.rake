namespace :trocos do
  desc "Set up the initial admin account and installation settings"
  task setup: :environment do
    if User.admin.exists?
      puts "An admin account already exists. Aborting."
      exit 1
    end

    puts "=== TrocOS Setup ==="
    puts

    print "Admin name: "
    name = $stdin.gets.chomp

    print "Admin email: "
    email = $stdin.gets.chomp

    print "Password: "
    password = $stdin.gets.chomp

    print "Site name [TrocOS]: "
    site_name = $stdin.gets.chomp
    site_name = "TrocOS" if site_name.blank?

    user = User.new(
      name: name,
      email_address: email,
      password: password,
      password_confirmation: password,
      role: :admin
    )

    if user.save
      Installation.instance.update!(site_name: site_name)
      puts
      puts "Admin account created for #{email}"
      puts "Site name set to '#{site_name}'"
      puts "Setup complete!"
    else
      puts
      puts "Failed to create admin: #{user.errors.full_messages.join(', ')}"
      exit 1
    end
  end
end
