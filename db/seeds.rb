puts "🌱 Seeding database..."

# Clear existing data
puts "Clearing existing data..."
Enrollment.destroy_all
Batch.destroy_all
Course.destroy_all
User.where.not(email: 'admin@konnector.ai').destroy_all
School.destroy_all

# Create Admin
puts "Creating admin user..."
admin = User.create!(
  email: 'admin@konnector.ai',
  password: 'password123',
  password_confirmation: 'password123',
  role: :admin
)

# Create Schools
puts "Creating schools..."
school1 = School.create!(
  name: 'Tech Academy',
  address: '123 Tech Street, Silicon Valley, CA 94025',
  contact_email: 'info@techacademy.com',
  contact_phone: '+1 (555) 123-4567'
)

school2 = School.create!(
  name: 'Business Institute',
  address: '456 Business Ave, New York, NY 10001',
  contact_email: 'contact@businessinstitute.com',
  contact_phone: '+1 (555) 987-6543'
)

school3 = School.create!(
  name: 'Design School',
  address: '789 Creative Blvd, Los Angeles, CA 90001',
  contact_email: 'hello@designschool.com',
  contact_phone: '+1 (555) 456-7890'
)

# Create School Admins
puts "Creating school admins..."
school_admin1 = User.create!(
  email: 'admin@techacademy.com',
  password: 'password123',
  password_confirmation: 'password123',
  role: :school_admin,
  school: school1
)

school_admin2 = User.create!(
  email: 'admin@businessinstitute.com',
  password: 'password123',
  password_confirmation: 'password123',
  role: :school_admin,
  school: school2
)

school_admin3 = User.create!(
  email: 'admin@designschool.com',
  password: 'password123',
  password_confirmation: 'password123',
  role: :school_admin,
  school: school3
)

# Create Courses for School 1
puts "Creating courses..."
course1 = Course.create!(
  school: school1,
  name: 'Full-Stack Web Development',
  description: 'Learn to build modern web applications using Ruby on Rails, React, and PostgreSQL. Master both frontend and backend development.',
  duration_weeks: 12
)

course2 = Course.create!(
  school: school1,
  name: 'Mobile App Development',
  description: 'Create native mobile applications for iOS and Android using React Native. Learn mobile-first design principles.',
  duration_weeks: 10
)

course3 = Course.create!(
  school: school1,
  name: 'Data Science & Machine Learning',
  description: 'Dive into Python, data analysis, and machine learning algorithms. Work with real-world datasets.',
  duration_weeks: 16
)

# Create Courses for School 2
course4 = Course.create!(
  school: school2,
  name: 'Digital Marketing Fundamentals',
  description: 'Master SEO, social media marketing, content strategy, and analytics to grow your online presence.',
  duration_weeks: 8
)

course5 = Course.create!(
  school: school2,
  name: 'Business Analytics',
  description: 'Learn data-driven decision making using Excel, SQL, and business intelligence tools.',
  duration_weeks: 10
)

# Create Courses for School 3
course6 = Course.create!(
  school: school3,
  name: 'UI/UX Design',
  description: 'Master user interface and user experience design using Figma, Adobe XD, and design thinking principles.',
  duration_weeks: 12
)

course7 = Course.create!(
  school: school3,
  name: 'Graphic Design',
  description: 'Learn professional graphic design using Adobe Creative Suite including Photoshop, Illustrator, and InDesign.',
  duration_weeks: 8
)

# Create Batches
puts "Creating batches..."

# Tech Academy Batches
batch1 = Batch.create!(
  course: course1,
  name: 'January 2025 Cohort',
  start_date: Date.today - 2.weeks,
  end_date: Date.today + 10.weeks,
  max_students: 30
)

batch2 = Batch.create!(
  course: course1,
  name: 'March 2025 Cohort',
  start_date: Date.today + 6.weeks,
  end_date: Date.today + 18.weeks,
  max_students: 25
)

batch3 = Batch.create!(
  course: course2,
  name: 'February 2025 Cohort',
  start_date: Date.today + 2.weeks,
  end_date: Date.today + 12.weeks,
  max_students: 20
)

batch4 = Batch.create!(
  course: course3,
  name: 'January 2025 Cohort',
  start_date: Date.today - 1.week,
  end_date: Date.today + 15.weeks,
  max_students: 25
)

# Business Institute Batches
batch5 = Batch.create!(
  course: course4,
  name: 'Q1 2025 Batch',
  start_date: Date.today - 3.weeks,
  end_date: Date.today + 5.weeks,
  max_students: 35
)

batch6 = Batch.create!(
  course: course5,
  name: 'Spring 2025',
  start_date: Date.today + 4.weeks,
  end_date: Date.today + 14.weeks,
  max_students: 30
)

# Design School Batches
batch7 = Batch.create!(
  course: course6,
  name: 'Winter 2025',
  start_date: Date.today - 1.week,
  end_date: Date.today + 11.weeks,
  max_students: 20
)

batch8 = Batch.create!(
  course: course7,
  name: 'Fast Track Q1',
  start_date: Date.today + 1.week,
  end_date: Date.today + 9.weeks,
  max_students: 15
)

# Create Students
puts "Creating students..."
students = []
20.times do |i|
  students << User.create!(
    email: "student#{i + 1}@example.com",
    password: 'password123',
    password_confirmation: 'password123',
    role: :student
  )
end

# Create Enrollments
puts "Creating enrollments..."

# Active enrollments (approved)
[ students[0], students[1], students[2], students[3], students[4] ].each_with_index do |student, index|
  Enrollment.create!(
    batch: batch1,
    student: student,
    status: :approved,
    request_date: Date.today - 3.weeks,
    approved_at: Date.today - 2.weeks,
    approved_by: school_admin1,
    progress: [ 25, 45, 60, 75, 50 ][index]
  )
end

[ students[5], students[6], students[7] ].each_with_index do |student, index|
  Enrollment.create!(
    batch: batch4,
    student: student,
    status: :approved,
    request_date: Date.today - 2.weeks,
    approved_at: Date.today - 1.week,
    approved_by: school_admin1,
    progress: [ 30, 40, 35 ][index]
  )
end

[ students[8], students[9], students[10] ].each_with_index do |student, index|
  Enrollment.create!(
    batch: batch5,
    student: student,
    status: :approved,
    request_date: Date.today - 4.weeks,
    approved_at: Date.today - 3.weeks,
    approved_by: school_admin2,
    progress: [ 70, 65, 80 ][index]
  )
end

[ students[11], students[12] ].each_with_index do |student, index|
  Enrollment.create!(
    batch: batch7,
    student: student,
    status: :approved,
    request_date: Date.today - 2.weeks,
    approved_at: Date.today - 1.week,
    approved_by: school_admin3,
    progress: [ 40, 35 ][index]
  )
end

# Pending enrollments (skip validation that checks if batch is full)
[ students[13], students[14], students[15] ].each do |student|
  enrollment = Enrollment.new(
    batch: batch2,
    student: student,
    status: :pending,
    request_date: Date.today - rand(1..5).days
  )
  enrollment.save(validate: false)
end

[ students[16], students[17] ].each do |student|
  enrollment = Enrollment.new(
    batch: batch3,
    student: student,
    status: :pending,
    request_date: Date.today - rand(1..3).days
  )
  enrollment.save(validate: false)
end

# Denied enrollment
enrollment = Enrollment.new(
  batch: batch1,
  student: students[18],
  status: :denied,
  request_date: Date.today - 1.week,
  approved_at: Date.today - 5.days,
  approved_by: school_admin1
)
enrollment.save(validate: false)

puts "\n✅ Seeding completed successfully!"
puts "\n📊 Summary:"
puts "  - Schools: #{School.count}"
puts "  - Users: #{User.count} (1 Admin, #{User.school_admins.count} School Admins, #{User.students.count} Students)"
puts "  - Courses: #{Course.count}"
puts "  - Batches: #{Batch.count}"
puts "  - Enrollments: #{Enrollment.count} (#{Enrollment.approved.count} approved, #{Enrollment.pending.count} pending, #{Enrollment.denied.count} denied)"

puts "\n🔐 Login Credentials:"
puts "  Admin:        admin@konnector.ai / password123"
puts "  School Admin: admin@techacademy.com / password123"
puts "  School Admin: admin@businessinstitute.com / password123"
puts "  School Admin: admin@designschool.com / password123"
puts "  Students:     student1@example.com to student20@example.com / password123"
