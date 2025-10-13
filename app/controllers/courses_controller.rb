class CoursesController < ApplicationController
  def course_number
    # Use the CourseNumbersService to fetch course numbers
    course_numbers = CourseNumbersService.new.list_course_numbers
    render json: { course_numbers: course_numbers }
  rescue StandardError => e
    Rails.logger.error "Error in course_number: #{e.message}"
    render json: { error: "Failed to fetch course numbers" }, status: :internal_server_error
  end

  def title
    # Use the CourseTitlesService to fetch course titles
    course_titles = CourseTitlesService.new.list_course_titles
    render json: { course_titles: course_titles }
  rescue StandardError => e
    Rails.logger.error "Error in title: #{e.message}"
    render json: { error: "Failed to fetch course titles" }, status: :internal_server_error
  end

  def all_courses
    course_titles = CourseTitlesService.new.list_course_titles
    course_numbers = CourseNumbersService.new.list_course_numbers
    semesters = SemesterEnrollmentsService.new.semesters_of_enrollment

    # Debugging: Log the fetched data
    Rails.logger.debug "Course Titles: #{course_titles.inspect}"
    Rails.logger.debug "Course Numbers: #{course_numbers.inspect}"
    Rails.logger.debug "Semesters: #{semesters.inspect}"

    # Check for mismatched array lengths
    if course_titles.length != course_numbers.length || course_titles.length != semesters.length
      Rails.logger.error "Data mismatch: Titles, numbers, and semesters arrays have different lengths"
      render json: { error: "Data mismatch between titles, numbers, and semesters" }, status: :unprocessable_entity
      return
    end

    # Combine titles, numbers, and semesters into a single structure
    courses = course_titles.map.with_index do |title, index|
      {
        course_number: course_numbers[index][:course_number],
        title: title,
        semester: semesters[index][:semester]
      }
    end

    render json: { courses: courses }
  rescue StandardError => e
    Rails.logger.error "Error in all_courses: #{e.message}"
    render json: { error: "Failed to fetch courses" }, status: :internal_server_error
  end

  def course_info
    # This will render app/views/courses/course_info.html.erb
  end
end