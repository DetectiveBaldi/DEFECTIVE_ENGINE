package data.chart.converters;

import haxe.Json;

import openfl.utils.Assets;

import flixel.util.FlxStringUtil;

import core.Paths;
import data.Chart;
import tools.TimeSortTools;

using StringTools;

class Psych0_5_2HChartConverter
{
    static var _noteTypeSwaps:Map<String, String> = null;

    public static var noteTypeSwaps(get, never):Map<String, String>;

    @:noCompletion
    static function get_noteTypeSwaps():Map<String, String>
    {
        if (_noteTypeSwaps == null)
            _noteTypeSwaps = NoteTypeSwaps.buildFromFile(Paths.data(Paths.json("data/chart/converters/Psych0_5_2HChartConverter/note-type-swaps")));

        return _noteTypeSwaps;
    }

    public static function buildFromFiles(chartPath:String, eventsPath:String):Chart
    {
        var output:Chart = new Chart();

        var raw:Dynamic = Json.parse(Assets.getText(chartPath));

        var rawEvents:Dynamic = null;

        if (Paths.exists(eventsPath))
            rawEvents = Json.parse(Assets.getText(eventsPath));

        raw = raw.song;

        var section:Dynamic = raw.notes[0];

        output.name = raw.song;
        
        var time:Float = 0.0;

        var tempo:Float = raw.bpm;

        var beatsPerMeasure:Int = section.sectionBeats ?? 4;

        output.timingPoints.push({time: 0.0, tempo: tempo, beatsPerMeasure: beatsPerMeasure});

        var keyCount:Int = 4;

        output.keyCount = keyCount;

        output.scrollSpeed = raw.speed;

        var character:String = "";

        for (i in 0 ... raw.notes.length)
        {
            section = raw.notes[i];
            
            var _section:Psych0_5_2HSection =
            {
                sectionNotes:
                [
                    for (j in 0 ... section.sectionNotes.length)
                    {
                        var note:Array<Dynamic> = section.sectionNotes[j];

                        {time: note[0], direction: note[1], length: note[2], type: note[3]}
                    }
                ],

                // This is broken in 0.5.2h.
                // The only reason I'm forcing it in the first place is because it affects the timing of preprogrammed camera focus events.
                // TODO: Look more into this.
                lengthInSteps: 16,

                typeOfSection: section.typeOfSection,

                mustHitSection: section.mustHitSection,

                gfSection: section.gfSection,

                bpm: section.bpm,

                changeBPM: section.changeBPM,

                altAnim: section.altAnim
            };

            character = _section.mustHitSection ? "player" : "opponent";

            output.events.push({time: time, name: "SetCamFocus", value: {x: 0.0, y: 0.0, charType: character,
                duration: -1.0, ease: "linear"}});

            var beatLength:Float = 60.0 / tempo * 1000.0;

            if (_section.changeBPM)
            {
                tempo = _section.bpm;

                beatLength = 60.0 / tempo * 1000.0;

                output.timingPoints.push({time: time, tempo: tempo, beatsPerMeasure: Math.floor(_section.lengthInSteps * 0.25)});
            }

            time += beatLength * _section.lengthInSteps * 0.25;

            for (j in 0 ... _section.sectionNotes.length)
            {
                var note:Psych0_5_2HNote = _section.sectionNotes[j];

                var type:String = note.type;

                if (type == "Hurt Note")
                    type = "hurt";
                else
                {
                    if (noteTypeSwaps.exists(type))
                        type = noteTypeSwaps[type];
                    else
                        type = "";
                }

                var kind:NoteKindData = {type: type, altAnimation: false, noAnimation: false, specSing: false, charIds: null}

                if (_section.altAnim || type == "Alt Animation")
                    kind.altAnimation = true;

                if (type == "No Animation")
                    kind.noAnimation = true;

                if (_section.gfSection || type == "GF Sing")
                    kind.specSing = true;

                output.notes.push({time: note.time, direction: note.direction % keyCount,  lane: ((note.direction > keyCount - 1)
                    ? !_section.mustHitSection : _section.mustHitSection) ? 1 : 0, length: Math.max(note.length - beatLength * 0.25, 0.0), kind: kind});
            }
        }

        output.spectator = raw.gfVersion;

        output.opponent = raw.player2;

        output.player = raw.player1;

        return output;
    }
}

typedef Psych0_5_2HSection =
{
    var sectionNotes:Array<Psych0_5_2HNote>;

    var lengthInSteps:Int;

    var typeOfSection:Int;

    var mustHitSection:Bool;

    var gfSection:Bool;

    var changeBPM:Bool;

    var bpm:Float;

    var altAnim:Bool;
};

typedef Psych0_5_2HEvent = TimedObject &
{
    var name:String;

    var value1:String;

    var value2:String;
};

typedef Psych0_5_2HNote = TimedObject &
{
    var direction:Int;

    var length:Float;

    var type:String;
};