require 'httpx'
require 'dotenv/load'
require 'json'

# Display course numbers from API
class CarmenAPI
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
      return
    end

    courses = JSON.parse(response.to_s)
    result = []

    puts "\nCourse Numbers:\n"
    courses.each_with_index do |course, index|
      code = course['course_code'] || ""
      name = course['name'] || ""
      match = (code.upcase.match(REGEX) || name.upcase.match(REGEX))
      next unless match

      number = "#{match[1]} #{match[2]}"
      result << { id: course['id'], course_number: number }

      puts "#{index + 1}. #{number} (Course ID: #{course['id']})"
    end

    # Return data so you can also write JSON for your HTML frontend
    result
  end
end

api = CarmenAPI.new
api.list_course_numbers