require 'httpx'
require 'dotenv/load'
require 'json'
require 'date'

class SemesterEnrollmentsService
  BASE_URL = "https://osu.instructure.com/api/v1"

  def initialize
    @token = ENV['CARMEN_API_TOKEN']
    raise "Missing CARMEN_API_TOKEN in .env file" unless @token
  end

  def semesters_of_enrollment
    # Make the HTTP GET request
    response = HTTPX.get(
      "#{BASE_URL}/courses?per_page=100",
      headers: { "Authorization" => "Bearer #{@token}" }
    )

    # Handle non-200 responses
    unless response.status == 200
      Rails.logger.error "Error fetching semesters: #{response.status}"
      return []
    end

    # Parse the response body
    courses = JSON.parse(response.to_s)

    # Map each course to its semester info
    courses.map do |course|
      start_date = course['start_at'] ? Date.parse(course['start_at']) : nil
      {
        course_number: course['course_code'],
        course_title: course['name'],
        semester: start_date ? semester_enrollments(start_date) : "Unknown Semester"
      }
    end
  end

  private

  def semester_enrollments(date)
    year = date.year
    case date.month
    when 1..4
      "Spring #{year}"
    when 5..7
      "Summer #{year}"
    else
      "Fall #{year}"
    end
  end
end