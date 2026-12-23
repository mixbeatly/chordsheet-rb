# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/chordsheet"

class ChordsheetTest < Minitest::Test
  def test_simple_chords
    assert_equal "A", Chordsheet.transpose_chord("G", 2)
    assert_equal "Am7", Chordsheet.transpose_chord("Gm7", 2)
    assert_equal "D/F#", Chordsheet.transpose_chord("C/E", 2)
    assert_equal "B", Chordsheet.transpose_chord("C", -1)
    assert_equal "Bb", Chordsheet.transpose_chord("A", 1, flats: true)
    assert_equal "C#sus4", Chordsheet.transpose_chord("Csus4", 13)
  end

  def test_words_are_not_chords
    refute Chordsheet.chord?("Be")
    refute Chordsheet.chord?("Dad")
    refute Chordsheet.chord?("Hello")
    assert Chordsheet.chord?("F#m7b5")
    assert Chordsheet.chord?("Cmaj7")
    assert Chordsheet.chord?("Bb/D")
  end

  def test_chord_line
    assert Chordsheet.chord_line?("| G   D | Em  C |")
    refute Chordsheet.chord_line?("A man walked in")
    refute Chordsheet.chord_line?("   ")
  end

  def test_columns_are_kept
    sheet  = "A       D       E\nsing it louder now\n"
    result = Chordsheet.transpose(sheet, 1)
    assert_equal "Bb      Eb      F\nsing it louder now\n", result
    before = sheet.lines[0].to_enum(:scan, /\S+/).map { Regexp.last_match.begin(0) }
    after  = result.lines[0].to_enum(:scan, /\S+/).map { Regexp.last_match.begin(0) }
    assert_equal before, after
  end

  def test_tight_chords_keep_a_space
    assert_equal "Bb Bb Bb", Chordsheet.transpose("A A A", 1, flats: true)
  end

  def test_chordpro
    assert_equal "[A]Ten little [D]fingers [note]", Chordsheet.transpose("[G]Ten little [C]fingers [note]", 2)
  end

  def test_up_and_down_returns_the_original
    sheet = "G   Em  C   D7\nla la la la\n"
    12.times { |n| assert_equal sheet, Chordsheet.transpose(Chordsheet.transpose(sheet, n), -n, flats: false) }
  end

  def test_chords
    assert_equal %w[G Em C], Chordsheet.chords("G  Em  C  G\nwords\n")
  end

  def test_errors
    assert_raises(ArgumentError) { Chordsheet.transpose_chord("H", 1) }
    assert_raises(ArgumentError) { Chordsheet.note_number("X") }
  end
end
