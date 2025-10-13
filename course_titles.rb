require 'httpx'
require 'dotenv/load'
require 'json'
require 'date'

#  CARMENAPI fetch and display course titles.
class CarmenAPI
  BASE_URL = "https://osu.instructure.com/api/v1"

  def initialize
    @token = ENV['CARMEN_API_TOKEN']
    raise "Missing CARMEN_API_TOKEN in .env file" unless @token
  end

  # fetch and display course titles
  def list_course_titles
    response = HTTPX.get(
      "#{BASE_URL}/courses?per_page=100",
      headers: { "Authorization" => "Bearer #{@token}" }
    )

    unless response.status == 200
      puts "Error: #{response.status}"
      return
    end

    # parse JSON response
    course_titles = JSON.parse(response.to_s)

    # display clean course titles
    puts "\nenrolled courses:"
    course_titles.each_with_index do |course, index|
      next unless course['name']
      # remove semester prefix like AU23, SP25 at the start
      clean_name = course['name'].gsub(/^(AU|SP)\d{2}\s*/, '')
      # remove everything in parentheses
      clean_name = clean_name.gsub(/\s*\(.*?\)/, '').strip
      puts "#{index + 1}. #{clean_name}"
    end
  end
  
end


api = CarmenAPI.new
api.list_course_titles
