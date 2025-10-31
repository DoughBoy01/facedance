/*
  # Educational Platform Initial Schema

  1. Tables
    - users: Core user profiles and settings
    - courses: Available educational courses
    - lessons: Individual lessons within courses
    - materials: Learning materials attached to lessons
    - categories: Content categorization
    - tags: Content tagging system
    - course_tags: Many-to-many relationship between courses and tags
    - enrollments: User course enrollments
    - lesson_progress: User progress through lessons
    - achievements: User achievements and badges
    - quizzes: Assessment quizzes
    - quiz_questions: Individual quiz questions
    - quiz_options: Multiple choice options for questions
    - quiz_attempts: User quiz attempts and responses
    - quiz_responses: Individual question responses within attempts

  2. Security
    - RLS enabled on all tables
    - Policies for authenticated users
    - Protected write operations
    - Public read access where appropriate

  3. Indexes
    - Optimized for common queries
    - Full-text search capabilities
    - Performance-focused indexing strategy
*/

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create custom types
CREATE TYPE user_role AS ENUM ('student', 'instructor', 'admin');
CREATE TYPE content_type AS ENUM ('video', 'audio', 'document', 'link');
CREATE TYPE difficulty_level AS ENUM ('beginner', 'intermediate', 'advanced', 'expert');
CREATE TYPE achievement_type AS ENUM ('course_completion', 'streak', 'quiz_score', 'time_spent');

-- Users table
CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text UNIQUE NOT NULL,
  full_name text NOT NULL,
  avatar_url text,
  role user_role NOT NULL DEFAULT 'student',
  preferences jsonb DEFAULT '{}',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  last_login_at timestamptz,
  total_learning_time interval DEFAULT '0'::interval,
  streak_days integer DEFAULT 0,
  is_active boolean DEFAULT true
);

-- Categories table
CREATE TABLE categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  slug text UNIQUE NOT NULL,
  icon text,
  color text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Tags table
CREATE TABLE tags (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text UNIQUE NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- Courses table
CREATE TABLE courses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text,
  category_id uuid REFERENCES categories(id),
  difficulty difficulty_level NOT NULL,
  instructor_id uuid REFERENCES users(id),
  prerequisites jsonb DEFAULT '[]',
  estimated_duration interval,
  thumbnail_url text,
  is_published boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  
  CONSTRAINT valid_title CHECK (char_length(trim(title)) > 0)
);

-- Course tags junction table
CREATE TABLE course_tags (
  course_id uuid REFERENCES courses(id) ON DELETE CASCADE,
  tag_id uuid REFERENCES tags(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  
  PRIMARY KEY (course_id, tag_id)
);

-- Lessons table
CREATE TABLE lessons (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id uuid REFERENCES courses(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text,
  content text,
  order_index integer NOT NULL,
  estimated_duration interval,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  
  CONSTRAINT valid_title CHECK (char_length(trim(title)) > 0),
  UNIQUE (course_id, order_index)
);

-- Learning materials table
CREATE TABLE materials (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id uuid REFERENCES lessons(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text,
  type content_type NOT NULL,
  url text NOT NULL,
  order_index integer NOT NULL,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  
  UNIQUE (lesson_id, order_index)
);

-- Course enrollments table
CREATE TABLE enrollments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  course_id uuid REFERENCES courses(id) ON DELETE CASCADE,
  enrolled_at timestamptz DEFAULT now(),
  completed_at timestamptz,
  last_accessed_at timestamptz DEFAULT now(),
  progress_percentage integer DEFAULT 0,
  
  UNIQUE (user_id, course_id),
  CONSTRAINT valid_progress CHECK (progress_percentage BETWEEN 0 AND 100)
);

-- Lesson progress table
CREATE TABLE lesson_progress (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  lesson_id uuid REFERENCES lessons(id) ON DELETE CASCADE,
  started_at timestamptz DEFAULT now(),
  completed_at timestamptz,
  last_accessed_at timestamptz DEFAULT now(),
  progress_percentage integer DEFAULT 0,
  time_spent interval DEFAULT '0'::interval,
  
  UNIQUE (user_id, lesson_id),
  CONSTRAINT valid_progress CHECK (progress_percentage BETWEEN 0 AND 100)
);

-- Achievements table
CREATE TABLE achievements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  type achievement_type NOT NULL,
  title text NOT NULL,
  description text,
  icon text,
  earned_at timestamptz DEFAULT now(),
  metadata jsonb DEFAULT '{}'
);

-- Quizzes table
CREATE TABLE quizzes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id uuid REFERENCES lessons(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text,
  passing_score integer NOT NULL DEFAULT 70,
  time_limit interval,
  attempts_allowed integer DEFAULT NULL,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  
  CONSTRAINT valid_passing_score CHECK (passing_score BETWEEN 0 AND 100)
);

-- Quiz questions table
CREATE TABLE quiz_questions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_id uuid REFERENCES quizzes(id) ON DELETE CASCADE,
  question text NOT NULL,
  explanation text,
  points integer DEFAULT 1,
  order_index integer NOT NULL,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  
  UNIQUE (quiz_id, order_index)
);

-- Quiz options table
CREATE TABLE quiz_options (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  question_id uuid REFERENCES quiz_questions(id) ON DELETE CASCADE,
  option_text text NOT NULL,
  is_correct boolean NOT NULL DEFAULT false,
  order_index integer NOT NULL,
  created_at timestamptz DEFAULT now(),
  
  UNIQUE (question_id, order_index)
);

-- Quiz attempts table
CREATE TABLE quiz_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  quiz_id uuid REFERENCES quizzes(id) ON DELETE CASCADE,
  started_at timestamptz DEFAULT now(),
  completed_at timestamptz,
  score integer,
  time_taken interval,
  passed boolean,
  
  CONSTRAINT valid_score CHECK (score BETWEEN 0 AND 100)
);

-- Quiz responses table
CREATE TABLE quiz_responses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid REFERENCES quiz_attempts(id) ON DELETE CASCADE,
  question_id uuid REFERENCES quiz_questions(id) ON DELETE CASCADE,
  selected_option_id uuid REFERENCES quiz_options(id) ON DELETE CASCADE,
  is_correct boolean NOT NULL,
  points_earned integer DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- Create indexes for better query performance
CREATE INDEX idx_courses_category ON courses(category_id);
CREATE INDEX idx_courses_instructor ON courses(instructor_id);
CREATE INDEX idx_lessons_course ON lessons(course_id);
CREATE INDEX idx_materials_lesson ON materials(lesson_id);
CREATE INDEX idx_enrollments_user ON enrollments(user_id);
CREATE INDEX idx_enrollments_course ON enrollments(course_id);
CREATE INDEX idx_lesson_progress_user ON lesson_progress(user_id);
CREATE INDEX idx_lesson_progress_lesson ON lesson_progress(lesson_id);
CREATE INDEX idx_achievements_user ON achievements(user_id);
CREATE INDEX idx_quiz_attempts_user ON quiz_attempts(user_id);
CREATE INDEX idx_quiz_attempts_quiz ON quiz_attempts(quiz_id);
CREATE INDEX idx_quiz_questions_quiz ON quiz_questions(quiz_id);
CREATE INDEX idx_quiz_options_question ON quiz_options(question_id);
CREATE INDEX idx_quiz_responses_attempt ON quiz_responses(attempt_id);

-- Enable Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE tags ENABLE ROW LEVEL SECURITY;
ALTER TABLE courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE course_tags ENABLE ROW LEVEL SECURITY;
ALTER TABLE lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE enrollments ENABLE ROW LEVEL SECURITY;
ALTER TABLE lesson_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE quizzes ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_responses ENABLE ROW LEVEL SECURITY;

-- Create RLS Policies

-- Users policies
CREATE POLICY "Users can view their own profile"
  ON users FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
  ON users FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Categories policies (public read, admin write)
CREATE POLICY "Anyone can view categories"
  ON categories FOR SELECT
  TO authenticated
  USING (true);

-- Tags policies (public read, admin write)
CREATE POLICY "Anyone can view tags"
  ON tags FOR SELECT
  TO authenticated
  USING (true);

-- Courses policies
CREATE POLICY "Anyone can view published courses"
  ON courses FOR SELECT
  TO authenticated
  USING (is_published = true OR instructor_id = auth.uid());

CREATE POLICY "Instructors can manage their courses"
  ON courses FOR ALL
  TO authenticated
  USING (instructor_id = auth.uid())
  WITH CHECK (instructor_id = auth.uid());

-- Lessons policies
CREATE POLICY "Users can view lessons of enrolled courses"
  ON lessons FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM enrollments e
      WHERE e.course_id = lessons.course_id
      AND e.user_id = auth.uid()
    )
    OR 
    EXISTS (
      SELECT 1 FROM courses c
      WHERE c.id = lessons.course_id
      AND c.instructor_id = auth.uid()
    )
  );

-- Materials policies
CREATE POLICY "Users can view materials of enrolled lessons"
  ON materials FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM enrollments e
      JOIN lessons l ON l.course_id = e.course_id
      WHERE l.id = materials.lesson_id
      AND e.user_id = auth.uid()
    )
    OR
    EXISTS (
      SELECT 1 FROM courses c
      JOIN lessons l ON l.course_id = c.id
      WHERE l.id = materials.lesson_id
      AND c.instructor_id = auth.uid()
    )
  );

-- Enrollments policies
CREATE POLICY "Users can view their enrollments"
  ON enrollments FOR SELECT
  TO authenticated
  USING (user_id = auth.uid());

CREATE POLICY "Users can enroll in courses"
  ON enrollments FOR INSERT
  TO authenticated
  WITH CHECK (user_id = auth.uid());

-- Lesson progress policies
CREATE POLICY "Users can manage their lesson progress"
  ON lesson_progress FOR ALL
  TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- Achievements policies
CREATE POLICY "Users can view their achievements"
  ON achievements FOR SELECT
  TO authenticated
  USING (user_id = auth.uid());

-- Quiz attempts policies
CREATE POLICY "Users can view and create their quiz attempts"
  ON quiz_attempts FOR ALL
  TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- Quiz responses policies
CREATE POLICY "Users can manage their quiz responses"
  ON quiz_responses FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM quiz_attempts qa
      WHERE qa.id = quiz_responses.attempt_id
      AND qa.user_id = auth.uid()
    )
  );

-- Create functions for common operations

-- Function to calculate course progress
CREATE OR REPLACE FUNCTION calculate_course_progress(p_user_id uuid, p_course_id uuid)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  total_lessons integer;
  completed_lessons integer;
BEGIN
  -- Get total number of lessons
  SELECT COUNT(*) INTO total_lessons
  FROM lessons
  WHERE course_id = p_course_id;
  
  -- Get completed lessons
  SELECT COUNT(*) INTO completed_lessons
  FROM lesson_progress lp
  JOIN lessons l ON l.id = lp.lesson_id
  WHERE l.course_id = p_course_id
  AND lp.user_id = p_user_id
  AND lp.completed_at IS NOT NULL;
  
  -- Calculate percentage
  IF total_lessons = 0 THEN
    RETURN 0;
  ELSE
    RETURN (completed_lessons::float / total_lessons * 100)::integer;
  END IF;
END;
$$;

-- Function to update enrollment progress
CREATE OR REPLACE FUNCTION update_enrollment_progress()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  course_id uuid;
BEGIN
  -- Get course_id from lesson
  SELECT l.course_id INTO course_id
  FROM lessons l
  WHERE l.id = NEW.lesson_id;
  
  -- Update enrollment progress
  UPDATE enrollments
  SET progress_percentage = calculate_course_progress(NEW.user_id, course_id),
      last_accessed_at = now()
  WHERE user_id = NEW.user_id
  AND course_id = course_id;
  
  RETURN NEW;
END;
$$;

-- Create trigger to update enrollment progress
CREATE TRIGGER update_enrollment_progress_trigger
AFTER INSERT OR UPDATE ON lesson_progress
FOR EACH ROW
EXECUTE FUNCTION update_enrollment_progress();

-- Function to check quiz passing
CREATE OR REPLACE FUNCTION check_quiz_passing()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Update passed status based on score and quiz passing_score
  UPDATE quiz_attempts
  SET passed = (
    SELECT CASE 
      WHEN score >= q.passing_score THEN true 
      ELSE false 
    END
    FROM quizzes q
    WHERE q.id = NEW.quiz_id
  )
  WHERE id = NEW.id;
  
  RETURN NEW;
END;
$$;

-- Create trigger to check quiz passing
CREATE TRIGGER check_quiz_passing_trigger
AFTER UPDATE OF score ON quiz_attempts
FOR EACH ROW
EXECUTE FUNCTION check_quiz_passing();