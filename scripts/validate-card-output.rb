#!/usr/bin/env ruby
# Validates that the generated card matches the identity and links in config.yml.
# This checks build output consistency; it does not prove that client-supplied
# contact details are authentic or that external websites are reachable.

require "date"
require "uri"
require "yaml"
require "nokogiri"

CONFIG_PATH = "config.yml"
OUTPUT_DIR = "_output"
INDEX_PATH = File.join(OUTPUT_DIR, "index.html")
ALLOWED_SCHEMES = %w[http https tel mailto].freeze

def fail_validation(message)
  warn "[card-validation] ERROR: #{message}"
  exit 1
end

def normalize_text(value)
  value.to_s.gsub(/\s+/, " ").strip
end

def validate_link_collection!(items, collection_name, rendered_hrefs)
  Array(items).each_with_index do |item, index|
    key = collection_name == "links" ? "link" : "social"
    entry = item.is_a?(Hash) ? item[key] : nil
    next unless entry.is_a?(Hash)

    url = entry["url"].to_s.strip
    fail_validation("#{collection_name}[#{index}] has no URL.") if url.empty?

    begin
      uri = URI.parse(url)
    rescue URI::InvalidURIError
      fail_validation("#{collection_name}[#{index}] has an invalid URL: #{url}")
    end

    unless ALLOWED_SCHEMES.include?(uri.scheme)
      fail_validation("#{collection_name}[#{index}] uses a disallowed URL scheme: #{uri.scheme.inspect}")
    end

    unless rendered_hrefs.include?(url)
      fail_validation("#{collection_name}[#{index}] URL was not found in generated HTML: #{url}")
    end
  end
end

fail_validation("#{CONFIG_PATH} was not found.") unless File.file?(CONFIG_PATH)
fail_validation("#{INDEX_PATH} was not generated.") unless File.file?(INDEX_PATH) && File.size?(INDEX_PATH)

config = YAML.load_file(CONFIG_PATH, permitted_classes: [Date, Time, Symbol]) || {}
expected_title = normalize_text(config["title"])
expected_name = normalize_text(config["name"])
fail_validation("config.yml must define a non-empty title.") if expected_title.empty?
fail_validation("config.yml must define a non-empty name.") if expected_name.empty?

document = Nokogiri::HTML(File.read(INDEX_PATH, encoding: "UTF-8"))
rendered_title = normalize_text(document.at_css("title")&.text)
body_text = normalize_text(document.at_css("body")&.text)

unless rendered_title == expected_title
  fail_validation("Generated page title does not match config.yml. Expected #{expected_title.inspect}; got #{rendered_title.inspect}.")
end

unless body_text.include?(expected_name)
  fail_validation("Generated page does not visibly contain the configured business name #{expected_name.inspect}.")
end

author_meta = document.at_css('meta[name="author"]')&.[]("content")
if author_meta && normalize_text(author_meta) != expected_name
  fail_validation("Generated author metadata does not match the configured business name.")
end

avatar = config["avatar"].to_s.strip
fail_validation("config.yml must define an avatar/logo path or URL.") if avatar.empty?

begin
  avatar_uri = URI.parse(avatar)
rescue URI::InvalidURIError
  fail_validation("The configured avatar/logo path is invalid: #{avatar}")
end

if avatar_uri.scheme
  unless %w[http https data].include?(avatar_uri.scheme)
    fail_validation("The configured avatar/logo uses a disallowed URL scheme: #{avatar_uri.scheme}")
  end
else
  relative_avatar = avatar.split(/[?#]/, 2).first.sub(/\A\.\//, "")
  output_root = File.expand_path(OUTPUT_DIR)
  avatar_path = File.expand_path(File.join(OUTPUT_DIR, relative_avatar))
  unless avatar_path.start_with?(output_root + File::SEPARATOR) && File.file?(avatar_path)
    fail_validation("The configured local avatar/logo was not found in generated output: #{avatar}")
  end
end

rendered_hrefs = document.css("a[href]").map { |node| node["href"] }
validate_link_collection!(config["links"], "links", rendered_hrefs)
validate_link_collection!(config["socials"], "socials", rendered_hrefs)

puts "[card-validation] PASS: generated title, business name, author metadata, logo/avatar, and configured links match config.yml."
puts "[card-validation] NOTE: external link availability and client ownership still require human verification."
