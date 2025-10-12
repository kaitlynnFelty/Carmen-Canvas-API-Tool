require 'httpx'
require 'dotenv/load'
require 'json'
require 'date'

class CarmenAPI
  BASE_URL = "https://osu.instructure.com/api/v1"

  def initialize
    @token = ENV['CARMEN_API_TOKEN']
    raise "Missing CARMEN_API_TOKEN in .env file" unless @token
  end

  def list_course_titles
    response = HTTPX.get(
      "#{BASE_URL}/courses?per_page=100",
      headers: { "Authorization" => "Bearer #{@token}" }
    )

    unless response.status == 200
      puts "Error: #{response.status}"
      return
    end

    course_titles = JSON.parse(response.to_s)

    puts "\n enrolled courses:"
    course_titles.each_with_index do |course, index|
      next unless course['name']
      puts "#{index + 1}. #{course['name']} (#{course['course_code']})"
    end
  end
end


api = CarmenAPI.new
api.list_course_titles
