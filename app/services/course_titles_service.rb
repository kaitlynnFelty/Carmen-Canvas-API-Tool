require 'httpx'
require 'dotenv/load'
require 'json'

# Fetch and display course titles
class CourseTitlesService
  BASE_URL = "https://osu.instructure.com/api/v1"

  def initialize
    @token = ENV['CARMEN_API_TOKEN']
    raise "Missing CARMEN_API_TOKEN in .env file" unless @token
  end

  # Fetch and return a list of course titles
  def list_course_titles
    response = HTTPX.get(
      "#{BASE_URL}/courses?per_page=100",
      headers: { "Authorization" => "Bearer #{@token}" }
    )

    unless response.status == 200
      Rails.logger.error "Error fetching course titles: #{response.status}"
      return []
    end

    # Parse JSON response
    courses = JSON.parse(response.to_s)

    # Extract course titles
    courses.map { |course| course['name'] }.compact
  end
end
