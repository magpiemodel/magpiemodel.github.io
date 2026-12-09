# Checks front matter and code fences of all tutorials in _tutorials/.
# Usage: ruby .github/scripts/check_tutorials.rb (from the repository root)
require "date"
require "yaml"

REQUIRED = %w[layout title shortID lastUpdated model modelVersion author level].freeze

def front_matter(text)
  match = text.match(/\A---\s*\n(.*?)\n---\s*$/m)
  return nil unless match

  YAML.safe_load(match[1], permitted_classes: [Date])
end

def fence_errors(text)
  errors = []
  open = nil # the fence string ("```", "~~~~", ...) of the open code block
  text.each_line.with_index(1) do |line, number|
    next unless (match = line.match(/^\s*(`{3,}|~{3,})\s*(\S*)/))

    fence, info = match[1], match[2]
    if open.nil?
      open = fence
      errors << "line #{number}: code block without a language tag" if info.empty?
    elsif fence[0] == open[0] && fence.length >= open.length && info.empty?
      open = nil
    end
  end
  errors << "code block opened but never closed" if open
  errors
end

authors = front_matter(File.read("contributors.md")).fetch("data").map { |person| person["id"] }
files = Dir.glob("_tutorials/*.md").sort
problems = Hash.new { |hash, key| hash[key] = [] }
short_ids = Hash.new { |hash, key| hash[key] = [] }

files.each do |file|
  text = File.read(file)
  begin
    meta = front_matter(text)
  rescue Psych::Exception => e
    problems[file] << "front matter is not valid YAML: #{e.message}"
    next
  end
  if meta.nil?
    problems[file] << "no front matter"
    next
  end

  (REQUIRED - meta.keys).each { |key| problems[file] << "missing front matter field '#{key}'" }
  problems[file] << "layout must be 'tutorial'" if meta.key?("layout") && meta["layout"] != "tutorial"
  short_ids[meta["shortID"]] << file if meta["shortID"]
  if meta.key?("lastUpdated") && !meta["lastUpdated"].is_a?(Date)
    problems[file] << "lastUpdated must be a date (YYYY-MM-DD)"
  end
  if meta.key?("modelVersion") && meta["modelVersion"].to_s !~ /\A\d+\.\d+\.\d+\z/
    problems[file] << "modelVersion must look like 4.14.2, not '#{meta["modelVersion"]}'"
  end
  problems[file] << "level must be an integer" if meta.key?("level") && !meta["level"].is_a?(Integer)
  if meta.key?("author")
    list = Array(meta["author"])
    problems[file] << "author list is empty" if list.empty?
    # The layout prints unknown values as they are, so full names are fine; an
    # unknown value without a space is most likely a missing or mistyped id.
    (list.map(&:to_s) - authors).reject { |name| name.include?(" ") }.each do |id|
      problems[file] << "author '#{id}' is not an id in contributors.md (use an id or a full name)"
    end
  end

  problems[file].concat(fence_errors(text))
end

short_ids.each do |id, owners|
  owners.each { |file| problems[file] << "shortID '#{id}' is also used by #{(owners - [file]).join(", ")}" } if owners.size > 1
end

problems.each do |file, list|
  list.each do |problem|
    puts "::error file=#{file}::#{problem}" if ENV["GITHUB_ACTIONS"]
    puts "#{file}: #{problem}"
  end
end
count = problems.values.sum(&:size)
puts "#{files.size} tutorials checked, #{count} problems"
exit(count.zero? ? 0 : 1)
