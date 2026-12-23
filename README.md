# chordsheet

Transpose plain-text chord sheets in Ruby and keep every chord above its syllable.

A chord sheet puts chords on one line and lyrics on the next. The column of each chord shows where it is played. If you replace `A` with `Bb` in a text editor, the line gets longer and every later chord moves one place to the right. This library keeps each chord in its own column.

No dependencies. Ruby 2.7 or newer.

## Use

```ruby
require "chordsheet"

sheet = <<~SONG
  A       D       E
  sing it louder now
SONG

puts Chordsheet.transpose(sheet, 1)
# Bb      Eb      F
# sing it louder now
```

ChordPro chords in square brackets work too:

```ruby
Chordsheet.transpose("[G]Ten little [C]fingers", 2)
# => "[A]Ten little [D]fingers"
```

Other methods:

| Call | Result |
| --- | --- |
| `Chordsheet.transpose_chord("C/E", 2)` | `"D/F#"` |
| `Chordsheet.chord?("F#m7b5")` | `true` |
| `Chordsheet.chords("G  Em  C  G")` | `["G", "Em", "C"]` |

## Sharps or flats

By default the library looks at the first chord after the change and picks flats for F, B flat, E flat, A flat and D flat major, and for their relative minors. Pass `flats: true` or `flats: false` to decide yourself.

## Limits

- A lyric line that holds only the word "A" looks exactly like a chord line, so it is transposed.
- If two chords have one space between them and the first one gets longer, the second moves right by one place, so that they do not touch.
- German note names (H for B) are not supported.

## Finding the number of semitones

The library needs to know how far to move. If you have a recording and do not know its key, a [key finder](https://mixbeatly.com/key-finder/) can estimate it from the audio. If you change the key for a singer, move the backing track by the same number of semitones with a [pitch shifter](https://mixbeatly.com/pitch-shifter/), so that the chords and the audio still match.

## Tests

```
ruby test/chordsheet_test.rb
```

## About

MIT licence. Made by the team at [Mixbeatly](https://mixbeatly.com/), who build free music tools for the browser. Written with help from an AI assistant and tested before release.
