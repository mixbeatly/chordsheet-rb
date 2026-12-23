# frozen_string_literal: true

require_relative "lib/chordsheet"

Gem::Specification.new do |s|
  s.name = "chordsheet"
  s.version = Chordsheet::VERSION
  s.summary = "Transpose plain-text chord sheets and keep every chord above its syllable"
  s.authors = ["Mixbeatly"]
  s.homepage = "https://mixbeatly.com/"
  s.license = "MIT"
  s.required_ruby_version = ">= 2.7"
  s.files = %w[lib/chordsheet.rb README.md LICENSE]
  s.metadata = { "source_code_uri" => "https://github.com/mixbeatly/chordsheet-rb" }
end
