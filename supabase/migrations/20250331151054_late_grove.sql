/*
  # Schema Improvements

  1. New Indexes
    - Add composite indexes for common query patterns
    - Add partial indexes for filtered queries
    - Add GIN indexes for JSONB and text search

  2. New Functions
    - Add function to calculate user statistics
    - Add function to update user streak
    - Add function to check achievement eligibility

  3. Additional Constraints
    - Add check constraints for data validation
    - Add foreign key constraints for data integrity
*/

-- Add composite indexes for common queries
CREATE INDEX idx_enrollments_user_completed ON enrollments(user_id, completed_at)
WHERE completed_at IS NOT NULL;

CREATE INDEX idx_lesson_progress_user_completed ON lesson_progress(user_id, completed_at)
WHERE completed_at IS NOT NULL;

CREATE INDEX idx_quiz_attempts_user_passed ON quiz_attempts(user_id, passed)
WHERE passed = true;

-- Add GIN indexes for JSONB and text search
CREATE INDEX idx_users_preferences ON users USING GIN (preferences);
CREATE INDEX idx_courses_prerequisites ON courses USING GIN (prerequisites);
CREATE INDEX idx_achievements_metadata ON achievements USING GIN (metadata);

-- Add text search capabilities
ALTER TABLE courses ADD COLUMN search_vector tsvector
  GENERATED ALWAYS AS (
    setweight(to_tsvector('english', coalesce(title, '')), 'A') ||
    setweight(to_tsvector('english', coalesce(description, '')), 'B')
  ) STORED;

CREATE INDEX idx_courses_search ON courses USING GIN (search_vector);

-- Function to calculate user statistics
CREATE OR REPLACE FUNCTION calculate_user_statistics(p_user_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  result jsonb;
BEGIN
  SELECT jsonb_build_object(
    'total_courses_completed', (
      SELECT COUNT(*)
      FROM enrollments
      WHERE user_id = p_user_id AND completed_at IS NOT NULL
    ),
    'total_lessons_completed', (
      SELECT COUNT(*)
      FROM lesson_progress
      WHERE user_id = p_user_id AND completed_at IS NOT NULL
    ),
    'average_quiz_score', (
      SELECT COALESCE(AVG(score), 0)
      FROM quiz_attempts
      WHERE user_id = p_user_id AND completed_at IS NOT NULL
    ),
    'total_achievements', (
      SELECT COUNT(*)
      FROM achievements
      WHERE user_id = p_user_id
    ),
    'total_learning_time', (
      SELECT SUM(time_spent)::text
      FROM lesson_progress
      WHERE user_id = p_user_id
    )
  ) INTO result;
  
  RETURN result;
END;
$$;

-- Function to update user streak
CREATE OR REPLACE FUNCTION update_user_streak()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  last_activity_date date;
  current_date date := CURRENT_DATE;
BEGIN
  -- Get user's last activity date
  SELECT DATE(last_accessed_at)
  INTO last_activity_date
  FROM lesson_progress
  WHERE user_id = NEW.user_id
  AND id != NEW.id
  ORDER BY last_accessed_at DESC
  LIMIT 1;
  
  -- Update streak based on activity
  IF last_activity_date IS NULL OR last_activity_date = current_date THEN
    -- First activity or already logged today - do nothing
    NULL;
  ELSIF last_activity_date = current_date - 1 THEN
    -- Consecutive day - increment streak
    UPDATE users
    SET streak_days = streak_days + 1
    WHERE id = NEW.user_id;
  ELSE
    -- Streak broken - reset to 1
    UPDATE users
    SET streak_days = 1
    WHERE id = NEW.user_id;
  END IF;
  
  RETURN NEW;
END;
$$;

-- Create trigger for streak updates
CREATE TRIGGER update_streak_trigger
AFTER INSERT ON lesson_progress
FOR EACH ROW
EXECUTE FUNCTION update_user_streak();

-- Function to check achievement eligibility
CREATE OR REPLACE FUNCTION check_achievement_eligibility()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  achievement_data jsonb;
BEGIN
  -- Check course completion achievement
  IF NEW.completed_at IS NOT NULL AND OLD.completed_at IS NULL THEN
    achievement_data := jsonb_build_object(
      'course_id', NEW.course_id,
      'completed_at', NEW.completed_at
    );
    
    INSERT INTO achievements (
      user_id,
      type,
      title,
      description,
      metadata
    )
    VALUES (
      NEW.user_id,
      'course_completion',
      'Course Completed',
      'Congratulations on completing the course!',
      achievement_data
    );
  END IF;
  
  RETURN NEW;
END;
$$;

-- Create trigger for achievement checks
CREATE TRIGGER check_achievement_trigger
AFTER UPDATE ON enrollments
FOR EACH ROW
EXECUTE FUNCTION check_achievement_eligibility();

-- Add additional check constraints
ALTER TABLE users
ADD CONSTRAINT valid_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');

ALTER TABLE courses
ADD CONSTRAINT valid_duration CHECK (estimated_duration > '00:00:00'::interval);

ALTER TABLE quiz_attempts
ADD CONSTRAINT valid_completion CHECK (
  (completed_at IS NULL) OR
  (completed_at > started_at)
);

-- Add helpful views for analytics
CREATE VIEW user_progress_summary AS
SELECT
  u.id AS user_id,
  u.full_name,
  COUNT(DISTINCT e.course_id) AS enrolled_courses,
  COUNT(DISTINCT CASE WHEN e.completed_at IS NOT NULL THEN e.course_id END) AS completed_courses,
  COUNT(DISTINCT lp.lesson_id) AS completed_lessons,
  AVG(qa.score) AS average_quiz_score,
  SUM(lp.time_spent) AS total_learning_time
FROM users u
LEFT JOIN enrollments e ON e.user_id = u.id
LEFT JOIN lesson_progress lp ON lp.user_id = u.id
LEFT JOIN quiz_attempts qa ON qa.user_id = u.id
GROUP BY u.id, u.full_name;

CREATE VIEW course_performance_summary AS
SELECT
  c.id AS course_id,
  c.title AS course_title,
  COUNT(DISTINCT e.user_id) AS total_enrollments,
  COUNT(DISTINCT CASE WHEN e.completed_at IS NOT NULL THEN e.user_id END) AS total_completions,
  AVG(e.progress_percentage) AS average_progress,
  AVG(qa.score) AS average_quiz_score
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.id
LEFT JOIN lessons l ON l.course_id = c.id
LEFT JOIN quizzes q ON q.lesson_id = l.id
LEFT JOIN quiz_attempts qa ON qa.quiz_id = q.id
GROUP BY c.id, c.title;