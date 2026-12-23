# frozen_string_literal: true

# Transpose plain-text chord sheets without breaking the layout.
#
# A chord sheet has chord lines above lyric lines. The position of each chord
# shows the syllable it belongs to. When a chord gets longer or shorter (`A` to
# `Bb`, for example), a simple search and replace moves every later chord away
# from its syllable. {Chordsheet.transpose} keeps each chord in its column.
#
# @example Move a song up two semitones
#   sheet = "G        D\nHappy birthday"
#   Chordsheet.transpose(sheet, 2)
#   # => "A        E\nHappy birthday"
module Chordsheet
  VERSION = "0.1.0"

  # Note names with sharps, starting from C.
  SHARPS = %w[C C# D D# E F F# G G# A A# B].freeze
  # Note names with flats, starting from C.
  FLATS = %w[C Db D Eb E F Gb G Ab A Bb B].freeze

  # Semitone number of each letter name.
  LETTERS = { "C" => 0, "D" => 2, "E" => 4, "F" => 5, "G" => 7, "A" => 9, "B" => 11 }.freeze

  # Keys that are normally written with flats, as semitone numbers of the major key.
  FLAT_KEYS = [1, 3, 5, 8, 10].freeze

  NOTE = /[A-G](?:#|b)?/
  QUALITY = /(?:maj|min|dim|aug|sus|add|omit|no|m|M|\+|-|°|ø|Δ|\d|#|b|\(|\)|,)*/
  # Matches one complete chord symbol such as `F#m7` or `C/E`.
  CHORD = %r{\A(#{NOTE})(#{QUALITY})(?:/(#{NOTE}))?\z}

  module_function

  # @param text [String] one word
  # @return [Boolean] true if the word is a chord symbol
  def chord?(text)
    CHORD.match?(text)
  end

  # A line counts as a chord line when every word on it is a chord, a bar line
  # or a repeat mark, and at least one word is a chord.
  #
  # @param line [String]
  # @return [Boolean]
  def chord_line?(line)
    words = line.split
    return false if words.empty?

    words.any? { |w| chord?(w) } &&
      words.all? { |w| chord?(w) || w.match?(/\A(?:[|:%]+|N\.?C\.?|x\d+|\(x?\d+x?\))\z/) }
  end

  # @param note [String] a note name such as `"Eb"`
  # @return [Integer] semitones above C, from 0 to 11
  # @raise [ArgumentError] if the text is not a note name
  def note_number(note)
    raise ArgumentError, "not a note name: #{note.inspect}" unless note.match?(/\A#{NOTE}\z/)

    accidental = { "#" => 1, "b" => -1 }.fetch(note[1], 0)
    (LETTERS.fetch(note[0]) + accidental) % 12
  end

  # Transposes one chord symbol. The quality (`m7`, `sus4`) is not changed.
  #
  # @param chord [String]
  # @param semitones [Integer] positive for up, negative for down
  # @param flats [Boolean] write black keys as flats
  # @return [String]
  # @raise [ArgumentError] if the text is not a chord
  def transpose_chord(chord, semitones, flats: false)
    match = CHORD.match(chord) or raise ArgumentError, "not a chord: #{chord.inspect}"
    names = flats ? FLATS : SHARPS
    root = names[(note_number(match[1]) + semitones) % 12]
    bass = match[3] && names[(note_number(match[3]) + semitones) % 12]
    [root, match[2], bass && "/#{bass}"].join
  end

  # Transposes a whole sheet. Lyric lines, titles and blank lines stay as they
  # are. ChordPro chords in square brackets are transposed as well.
  #
  # @param sheet [String]
  # @param semitones [Integer]
  # @param flats [Boolean, nil] nil chooses sharps or flats from the first chord
  # @return [String]
  def transpose(sheet, semitones, flats: nil)
    flats = prefer_flats?(sheet, semitones) if flats.nil?
    sheet.lines.map do |line|
      if chord_line?(line)
        transpose_line(line, semitones, flats)
      else
        line.gsub(/\[([^\]\s]+)\]/) do |whole|
          chord?(Regexp.last_match(1)) ? "[#{transpose_chord(Regexp.last_match(1), semitones, flats: flats)}]" : whole
        end
      end
    end.join
  end

  # Lists the different chords in a sheet, in order of first use.
  #
  # @param sheet [String]
  # @return [Array<String>]
  def chords(sheet)
    sheet.lines.flat_map do |line|
      if chord_line?(line)
        line.split.select { |w| chord?(w) }
      else
        line.scan(/\[([^\]\s]+)\]/).flatten.select { |w| chord?(w) }
      end
    end.uniq
  end

  # @api private
  def prefer_flats?(sheet, semitones)
    first = chords(sheet).first or return false
    match = CHORD.match(first)
    number = (note_number(match[1]) + semitones) % 12
    number = (number + 3) % 12 if match[2].match?(/\Am(?!aj)|\Amin/)
    FLAT_KEYS.include?(number)
  end

  # @api private
  def transpose_line(line, semitones, flats)
    body = line.chomp
    ending = line[body.length..]
    out = +""
    body.to_enum(:scan, /\S+/).each do
      word = Regexp.last_match(0)
      column = Regexp.last_match.begin(0)
      word = transpose_chord(word, semitones, flats: flats) if chord?(word)
      if out.length < column
        out << " " * (column - out.length)
      elsif !out.empty?
        out << " "
      end
      out << word
    end
    out + ending
  end
end
