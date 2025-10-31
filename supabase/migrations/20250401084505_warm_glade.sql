/*
  # Initial Data Seeding

  This migration populates the database with initial data including:
  - Categories for financial education
  - Sample users (admin, instructor, student)
  - Initial courses and lessons
  - Sample quizzes and materials
  
  The migration includes data verification to ensure proper insertion.
*/

DO $$
BEGIN
  -- Insert Categories
  INSERT INTO categories (id, name, description, slug, icon, color) VALUES
    ('11111111-1111-1111-1111-111111111111', 'Banking & Financial Institutions', 'Learn about banking basics, financial planning, and understanding bank services', 'banking', 'calculator', '#4F46E5'),
    ('22222222-2222-2222-2222-222222222222', 'Understanding Credit & Debt', 'Explore credit scores, loans, debt management, and responsible borrowing', 'credit', 'book', '#EC4899'),
    ('33333333-3333-3333-3333-333333333333', 'Saving & Investing', 'Discover strategies for saving money and investing for the future', 'saving', 'globe', '#10B981'),
    ('44444444-4444-4444-4444-444444444444', 'Understanding Taxes', 'Learn about different types of taxes and understanding income tax', 'taxes', 'calculator', '#F59E0B'),
    ('55555555-5555-5555-5555-555555555555', 'Career & Salary', 'Develop skills for job searching, career advancement, and salary negotiation', 'career', 'book', '#3B82F6'),
    ('66666666-6666-6666-6666-666666666666', 'Consumer Awareness', 'Learn smart shopping practices and how to protect yourself as a consumer', 'consumer', 'globe', '#6366F1'),
    ('77777777-7777-7777-7777-777777777777', 'Economic Awareness', 'Understand economic principles and how they impact your financial life', 'economic', 'globe', '#8B5CF6'),
    ('88888888-8888-8888-8888-888888888888', 'Entrepreneurship', 'Learn about starting a business and entrepreneurial skills', 'entrepreneurship', 'book', '#D946EF'),
    ('99999999-9999-9999-9999-999999999999', 'Online Financial Safety', 'Protect yourself from scams and ensure your financial data is secure online', 'safety', 'calculator', '#EF4444');

  -- Verify categories insertion
  IF (SELECT COUNT(*) FROM categories) != 9 THEN
    RAISE EXCEPTION 'Categories not properly inserted';
  END IF;

  -- Insert sample users
  INSERT INTO users (id, email, full_name, role, avatar_url) VALUES
    ('00000000-0000-0000-0000-000000000001', 'admin@example.com', 'Admin User', 'admin', 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=250'),
    ('00000000-0000-0000-0000-000000000002', 'instructor@example.com', 'John Smith', 'instructor', 'https://images.unsplash.com/photo-1599566150163-29194dcaad36?q=80&w=250'),
    ('00000000-0000-0000-0000-000000000003', 'student@example.com', 'Alex Johnson', 'student', 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?q=80&w=250');

  -- Verify users insertion
  IF (SELECT COUNT(*) FROM users) != 3 THEN
    RAISE EXCEPTION 'Users not properly inserted';
  END IF;

  -- Insert courses
  INSERT INTO courses (id, title, description, category_id, difficulty, instructor_id, estimated_duration, is_published) VALUES
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Banking Basics', 'An introduction to banking services, account types, and how banks work.', '11111111-1111-1111-1111-111111111111', 'beginner', '00000000-0000-0000-0000-000000000002', interval '30 minutes', true),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Understanding Credit', 'Learn what credit is and how it affects your financial life.', '22222222-2222-2222-2222-222222222222', 'beginner', '00000000-0000-0000-0000-000000000002', interval '45 minutes', true),
    ('cccccccc-cccc-cccc-cccc-cccccccccccc', 'Setting Financial Goals', 'Learn how to set SMART financial goals that motivate you to save.', '33333333-3333-3333-3333-333333333333', 'beginner', '00000000-0000-0000-0000-000000000002', interval '25 minutes', true);

  -- Verify courses insertion
  IF (SELECT COUNT(*) FROM courses) != 3 THEN
    RAISE EXCEPTION 'Courses not properly inserted';
  END IF;

  -- Insert lessons for all courses
  INSERT INTO lessons (id, course_id, title, description, order_index, estimated_duration) VALUES
    -- Banking Basics lessons
    ('dddddddd-dddd-dddd-dddd-dddddddddddd', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Introduction to Banking', 'Understanding basic banking concepts and services', 1, interval '10 minutes'),
    ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Types of Bank Accounts', 'Exploring different types of bank accounts and their purposes', 2, interval '10 minutes'),
    ('ffffffff-ffff-ffff-ffff-ffffffffffff', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Banking Safety', 'Learning about banking security and protecting your accounts', 3, interval '10 minutes'),
    -- Understanding Credit lessons
    ('11111111-2222-3333-4444-555555555555', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'What is Credit?', 'Basic concepts of credit and its importance', 1, interval '15 minutes'),
    ('22222222-3333-4444-5555-666666666666', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Credit Scores', 'Understanding credit scores and how they work', 2, interval '15 minutes'),
    ('33333333-4444-5555-6666-777777777777', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Building Good Credit', 'Strategies for building and maintaining good credit', 3, interval '15 minutes'),
    -- Financial Goals lessons
    ('44444444-5555-6666-7777-888888888888', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'Setting SMART Goals', 'Learn how to set specific, measurable, achievable, relevant, and time-bound goals', 1, interval '8 minutes'),
    ('55555555-6666-7777-8888-999999999999', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'Creating a Savings Plan', 'Developing a practical plan to achieve your financial goals', 2, interval '8 minutes'),
    ('66666666-7777-8888-9999-aaaaaaaaaaaa', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'Tracking Progress', 'Methods for tracking and adjusting your financial goals', 3, interval '9 minutes');

  -- Verify lessons insertion
  IF (SELECT COUNT(*) FROM lessons) != 9 THEN
    RAISE EXCEPTION 'Lessons not properly inserted';
  END IF;

  -- Insert materials
  INSERT INTO materials (id, lesson_id, title, type, url, order_index) VALUES
    ('77777777-8888-9999-aaaa-bbbbbbbbbbbb', 'dddddddd-dddd-dddd-dddd-dddddddddddd', 'Banking Introduction Video', 'video', 'https://example.com/videos/banking-intro.mp4', 1),
    ('88888888-9999-aaaa-bbbb-cccccccccccc', '11111111-2222-3333-4444-555555555555', 'Understanding Credit Basics', 'video', 'https://example.com/videos/credit-basics.mp4', 1),
    ('99999999-aaaa-bbbb-cccc-dddddddddddd', '44444444-5555-6666-7777-888888888888', 'Financial Goals Audio Guide', 'audio', 'https://example.com/audio/financial-goals.mp3', 1);

  -- Verify materials insertion
  IF (SELECT COUNT(*) FROM materials) != 3 THEN
    RAISE EXCEPTION 'Materials not properly inserted';
  END IF;

  -- Insert quizzes and questions
  INSERT INTO quizzes (id, lesson_id, title, description) VALUES
    ('aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee', 'dddddddd-dddd-dddd-dddd-dddddddddddd', 'Banking Basics Quiz', 'Test your understanding of basic banking concepts'),
    ('bbbbbbbb-cccc-dddd-eeee-ffffffffffff', '11111111-2222-3333-4444-555555555555', 'Credit Fundamentals Quiz', 'Check your knowledge of credit basics'),
    ('cccccccc-dddd-eeee-ffff-111111111111', '44444444-5555-6666-7777-888888888888', 'Financial Goals Quiz', 'Verify your understanding of SMART financial goals');

  -- Verify quizzes insertion
  IF (SELECT COUNT(*) FROM quizzes) != 3 THEN
    RAISE EXCEPTION 'Quizzes not properly inserted';
  END IF;

  -- Insert quiz questions and options
  INSERT INTO quiz_questions (id, quiz_id, question, order_index) VALUES
    ('dddddddd-eeee-ffff-1111-222222222222', 'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee', 'Which of the following is typically NOT a service provided by banks?', 1),
    ('eeeeeeee-ffff-1111-2222-333333333333', 'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee', 'What is the main difference between a checking account and a savings account?', 2);

  INSERT INTO quiz_options (id, question_id, option_text, is_correct, order_index) VALUES
    ('ffff1111-2222-3333-4444-555555555555', 'dddddddd-eeee-ffff-1111-222222222222', 'Checking accounts', false, 1),
    ('11112222-3333-4444-5555-666666666666', 'dddddddd-eeee-ffff-1111-222222222222', 'Stock market guarantees', true, 2),
    ('22223333-4444-5555-6666-777777777777', 'dddddddd-eeee-ffff-1111-222222222222', 'Savings accounts', false, 3),
    ('33334444-5555-6666-7777-888888888888', 'dddddddd-eeee-ffff-1111-222222222222', 'Personal loans', false, 4),
    ('44445555-6666-7777-8888-999999999999', 'eeeeeeee-ffff-1111-2222-333333333333', 'Checking accounts earn more interest', false, 1),
    ('55556666-7777-8888-9999-aaaaaaaaaaaa', 'eeeeeeee-ffff-1111-2222-333333333333', 'Savings accounts are designed for frequent transactions', false, 2),
    ('66667777-8888-9999-aaaa-bbbbbbbbbbbb', 'eeeeeeee-ffff-1111-2222-333333333333', 'Checking accounts are designed for frequent transactions', true, 3),
    ('77778888-9999-aaaa-bbbb-cccccccccccc', 'eeeeeeee-ffff-1111-2222-333333333333', 'Savings accounts don''t allow withdrawals', false, 4);

  -- Enroll sample student in courses
  INSERT INTO enrollments (id, user_id, course_id, progress_percentage) VALUES
    ('88889999-aaaa-bbbb-cccc-dddddddddddd', '00000000-0000-0000-0000-000000000003', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 0),
    ('9999aaaa-bbbb-cccc-dddd-eeeeeeeeeeee', '00000000-0000-0000-0000-000000000003', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 0),
    ('aaaabbbb-cccc-dddd-eeee-ffffffffffff', '00000000-0000-0000-0000-000000000003', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 0);

  -- Verify enrollments insertion
  IF (SELECT COUNT(*) FROM enrollments) != 3 THEN
    RAISE EXCEPTION 'Enrollments not properly inserted';
  END IF;

END $$;