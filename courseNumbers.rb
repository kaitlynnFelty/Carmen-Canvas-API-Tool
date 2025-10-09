# frozen_string_literal: true

# Shruti's method: Extract all course numbers (short codes) from the Canvas course list
# Canvas uses the "course_code" field for short identifiers like "CSE 3901"
# Docs: https://canvas.instructure.com/doc/api/courses.html
module courseNumbers
  # @param courses [Array<Hash>] Array of course objects returned from Canvas API
  # @return [Array<String>] List of course numbers (e.g., ["CSE 3901", "STAT 2480"])
  def self.course_numbers(courses)
    courses.filter_map do |course|
      # Primary: course_code is the standard short code
      code = course["course_code"]&.strip

      # Fallback: SIS ID or heuristic if course_code is missing
      code ||= course["sis_course_id"]
      code ||= course["name"]&.split(":")&.first&.strip

      code unless code.nil? || code.empty?
    end
  end
end