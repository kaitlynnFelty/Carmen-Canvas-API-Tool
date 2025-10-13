require_relative '../course_titles.rb'
require_relative '../semester_enrollments.rb'
require_relative '../course_numbers.rb'

class CoursesController < ApplicationController
  def course_number
    api = CourseNumbers.new
    class_id = params[:class_id]
    course_number = api.print_json(class_id)
    render json: { course_number: course_number }
  end

  def title
    api = CarmenAPI.new
    class_id = params[:class_id]
    title = api.list_course_titles(class_id)
    render json: { title: title }
  end

  def semester
    api = CarmenAPI.new
    class_id = params[:class_id]
    semester = api.semester_enrollments(class_id)
    render json: { semester: semester }
  end

  def all_courses
    # Initialize the APIs
    course_titles_api = CarmenAPI.new
    # course_numbers_api = CourseNumbers.new
    semester_enrollments_api = CarmenAPI.new

    # Fetch data from the APIs
    course_titles = course_titles_api.list_course_titles
    # course_numbers = course_numbers_api.list_course_numbers
    semesters = semester_enrollments_api.list_semester_enrollments

    # Combine the data into a single structure
    courses = course_titles.map.with_index do |title, index|
      {
        # course_number: course_numbers[index],
        title: title,
        semester: semesters[index]
      }
    end

    # Render the combined data as JSON
    render json: { courses: courses }
  end
end