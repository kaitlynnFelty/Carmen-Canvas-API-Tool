require_relative '../course_titles.rb'
require_relative '../semester_enrollments.rb'
require_relative '../course_numbers.rb'

class CoursesController < ApplicationController
  def course_number
    api = CarmenAPI.new
    course_numbers = api.list_course_numbers
    render json: { course_numbers: course_numbers }
  end

  def title
    api = CarmenAPI.new
    course_titles = api.list_course_titles
    render json: { course_titles: course_titles }
  end

  def all_courses
    # Initialize the API
    api = CarmenAPI.new

    # Fetch course titles and numbers
    course_titles = api.list_course_titles
    course_numbers = api.list_course_numbers

    # Combine the data into a single structure
    courses = course_titles.map.with_index do |title, index|
      {
        course_number: course_numbers[index],
        title: title
      }
    end

    # Render the combined data as JSON
    render json: { courses: courses }
  end
end