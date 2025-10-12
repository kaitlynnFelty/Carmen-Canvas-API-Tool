require 'json'
require 'net/http'
require 'uri'

begin
  require 'dotenv/load'
rescue LoadError
end

module CourseNumbers
  CANVAS_BASE_URL = 'https://osu.instructure.com/api/v1'
  PER_PAGE        = 100

  class << self
    def fetch_all(enrollment_state: 'active')
      token = ENV['CANVAS_TOKEN']
      raise 'Missing CANVAS_TOKEN in environment (put it in .env and never commit it)' if token.to_s.strip.empty?

      courses = paginate_courses(token, enrollment_state: enrollment_state)

      rows = courses.map { |c| extract_course_number_row(c) }.compact
      # ensure uniqueness by course id
      rows.uniq { |r| r[:id] }
    end

    def print_json(enrollment_state: 'active')
      puts JSON.pretty_generate(fetch_all(enrollment_state: enrollment_state))
    end

    private

    def paginate_courses(token, enrollment_state:)
      url = URI("#{CANVAS_BASE_URL}/courses?enrollment_state=#{URI.encode_www_form_component(enrollment_state)}&include[]=term&per_page=#{PER_PAGE}")
      all = []

      loop do
        resp = http_get(url, token)
        raise_http_error!(resp)

        body = JSON.parse(resp.body)
        all.concat(body)

        # handle Link or link header
        next_link = parse_next_link(resp['Link'] || resp['link'])
        break unless next_link

        url = URI(next_link)
      end

      all
    end

    def http_get(uri, token)
      req = Net::HTTP::Get.new(uri)
      req['Authorization'] = "Bearer #{token}"
      req['Accept'] = 'application/json'
      Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https', read_timeout: 20, open_timeout: 10) do |http|
        http.request(req)
      end
    end

    def raise_http_error!(resp)
      return if resp.is_a?(Net::HTTPSuccess)
      msg = "Canvas API error: #{resp.code} #{resp.message}"
      begin
        detail = JSON.parse(resp.body)
        # Canvas often returns { "errors": [ { "message": "..."} ] }
        if detail.is_a?(Hash) && detail['errors']
          errs = Array(detail['errors']).map { |e| e['message'] || e }.join('; ')
          msg << " - #{errs}"
        end
      rescue
        # ignore parse errors
      end
      raise msg
    end

    def parse_next_link(link_header)
      return nil if link_header.nil?
      link_header.split(',').each do |part|
        url_part, rel_part = part.split(';', 2).map(&:strip)
        next unless rel_part&.include?('rel="next"')
        return url_part[/<(.*)>/, 1]
      end
      nil
    end

    COURSE_NUM_REGEX = /
      \b
      ([A-Z&]{2,6})
      [\s\-]*
      (\d{3,4}(?:\.\d{1,2})?[A-Z]?)
      \b
    /x.freeze

    def extract_course_number_row(course)
      id          = course['id']
      course_code = safe_str(course['course_code'])
      name        = safe_str(course['name'])

      number, src = extract_from(course_code, 'course_code')
      number, src = extract_from(name, 'name') if number.nil?
      return nil if number.nil?

      {
        id: id,
        course_number: number,
        source: src,
        raw_course_code: course_code,
        raw_name: name
      }
    end

    def extract_from(text, source_label)
      return [nil, nil] if text.nil? || text.empty?
      if (m = text.upcase.match(COURSE_NUM_REGEX))
        subject = m[1]
        number  = m[2]
        return ["#{subject} #{number}", source_label]
      end
      [nil, nil]
    end

    def safe_str(v)
      v.is_a?(String) ? v.strip : nil
    end
  end
end

if $PROGRAM_NAME == __FILE__
  state = ENV['ENROLLMENT_STATE'] || 'active'
  CourseNumbers.print_json(enrollment_state: state)
end
