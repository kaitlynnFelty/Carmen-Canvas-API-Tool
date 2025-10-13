require 'httpx'
require 'dotenv/load'
require 'json'

# Display course numbers from API
class CourseNumbersService
  BASE_URL = "https://osu.instructure.com/api/v1"
  REGEX = /\b([A-Z]{2,6})[\s\-]*(\d{3,4}(?:\.\d{1,2})?[A-Z]?)\b/

  def initialize
    @token = ENV['CARMEN_API_TOKEN']
    raise "Missing CARMEN_API_TOKEN in .env file" unless @token
  end

  # List course numbers for all active courses
  def list_course_numbers
    response = HTTPX.get(
      "#{BASE_URL}/courses?per_page=100&include[]=term",
      headers: { "Authorization" => "Bearer #{@token}", "Accept" => "application/json" }
    )

    unless response.status == 200
      puts "Error: #{response.status}"
      return []
    end

    courses = JSON.parse(response.to_s)
    result = []

    courses.each_with_index do |course, index|
      code = course['course_code'] || ""
      name = course['name'] || ""

      # Try to match the course number using REGEX
      match = (code.upcase.match(REGEX) || name.upcase.match(REGEX))

      if match
        # If a match is found, use the matched course number
        number = "#{match[1]} #{match[2]}"
      else
        # If no match is found, use a fallback value
        number = code.empty? ? "UNKNOWN" : code
      end

      # Add the course to the result
      result << { id: course['id'], course_number: number }
    end

    result
  end
end