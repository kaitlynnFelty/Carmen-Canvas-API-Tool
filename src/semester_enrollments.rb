require 'httpx'
require 'dotenv/load'
require 'json'
require 'date'

class CarmenAPI
  #starting point for every request
  BASE_URL = "https://osu.instructure.com/api/v1"

  def initialize
    #loads private API key from .env file
    @token = ENV['CARMEN_API_TOKEN']
  end
 
  def semesters_of_enrollment
    #make the HTTP GET request (like dad joke class example)
    response = HTTPX.get(
      "#{BASE_URL}/courses?per_page=100",
      headers: { "Authorization" => "Bearer #{@token}" }
    )

    #response body is often in JSON so need to parse it
    courses = JSON.parse(response.to_s)

    #map each course to its semester info
    courses.map do |course|
      next unless course['start_at']

      start_date = Date.parse(course['start_at'])
      {
        course_code: course['course_code'],
        course_name: course['name'],
        semester: semester_enrollments(start_date)
      }
    end.compact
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