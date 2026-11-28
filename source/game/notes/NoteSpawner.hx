package game.notes;

import flixel.FlxBasic;
import flixel.FlxG;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.group.FlxGroup.FlxTypedGroup;

import core.AssetCache;
import core.Paths;
import data.Chart;
import interfaces.IBeatDispatcher;
import game.notes.types.CautionNote;
import game.notes.types.DeathNote;
import game.notes.types.HurtNote;
import music.Conductor;

using StringTools;

using flixel.util.FlxDestroyUtil;

class NoteSpawner extends FlxBasic
{
    public var beatDispatcher:IBeatDispatcher;

    public var conductor(get, never):Conductor;

    @:noCompletion
    function get_conductor():Conductor
    {
        return beatDispatcher?.conductor;
    }

    public var strumlines:Array<Strumline>;

    public var notes:Array<Note>;

    public var sustains:Array<Sustain>;

    public var trails:Array<SustainTrail>;

    public function new(beatDispatcher:IBeatDispatcher):Void
    {
        super();

        visible = false;

        this.beatDispatcher = beatDispatcher;

        strumlines = new Array<Strumline>();

        notes = new Array<Note>();

        sustains = new Array<Sustain>();

        trails = new Array<SustainTrail>();
    }

    override function update(elapsed:Float):Void
    {
        super.update(elapsed);

        for (strumline in strumlines)
        {
            var noteData:Array<NoteData> = strumline.noteData;

            var noteIndex:Int = strumline.noteIndex;

            while (noteIndex < noteData.length)
            {
                var customNoteData:NoteData = noteData[noteIndex];

                var spawnDistanceMs:Float = camera.height / 0.45 / strumline.scrollSpeed;

                if (customNoteData.time >= conductor.time + spawnDistanceMs)
                    break;

                var note:Note = null;

                for (i in 0 ... notes.length)
                {
                    var loopNote:Note = notes[i];

                    if (!loopNote.exists && customNoteData.kind.type == loopNote.kind.type)
                    {
                        note = loopNote;

                        break;
                    }
                }

                if (note == null)
                    note = noteFactory(customNoteData);

                note.data = customNoteData;

                note.revive();

                note.setPosition(FlxG.width, FlxG.height);

                note.strumline = strumline;

                notes.push(note);

                strumline.notes.add(note);

                strumline.onNoteSpawn.dispatch(note);

                if (note.length > 0.0)
                {
                    var sustain:Sustain = null;

                    for (i in 0 ... sustains.length)
                    {
                        var loopSustain:Sustain = sustains[i];

                        if (!loopSustain.exists)
                        {
                            sustain = loopSustain;

                            break;
                        }
                    }

                    if (sustain == null)
                        sustain = sustainFactory();

                    sustain.frames = note.frames;

                    sustain.addAnimations();

                    sustain.revive();

                    sustain.setPosition(FlxG.width, FlxG.height);

                    sustain.note = note;

                    sustains.push(sustain);

                    strumline.sustains.add(sustain);

                    note.sustain = sustain;

                    var trail:SustainTrail = null;

                    for (i in 0 ... trails.length)
                    {
                        var loopTrail:SustainTrail = trails[i];

                        if (!loopTrail.exists)
                        {
                            trail = loopTrail;

                            break;
                        }
                    }

                    if (trail == null)
                        trail = trailFactory();

                    trail.frames = sustain.frames;

                    trail.addAnimations();

                    trail.revive();

                    trail.setPosition(FlxG.width, FlxG.height);

                    trail.flipY = strumline.downscroll;

                    trail.note = note;

                    if (!trails.contains(trail))
                        trails.push(trail);

                    strumline.trails.add(trail);

                    note.trail = trail;
                }

                noteIndex++;
            }

            strumline.noteIndex = noteIndex;
        }
    }

    override function destroy():Void
    {
        super.destroy();

        strumlines = null;

        notes = notes.destroyArray();

        sustains = sustains.destroyArray();

        trails = trails.destroyArray();
    }

    public function forceNoteIndexTo(newTime:Float):Void
    {
        for (strumline in strumlines)
        {
            var noteData:Array<NoteData> = strumline.noteData;

            var noteIndex:Int = 0;

            while (noteIndex < noteData.length && noteData[noteIndex].time <= newTime)
                noteIndex++;

            strumline.noteIndex = noteIndex;
        }
    }

    public function clearNotesBefore(newTime:Float):Void
    {
        for (strumline in strumlines)
        {
            var i:Int = strumline.notes.members.length - 1;

            while (i >= 0.0)
            {
                var note:Note = strumline.notes.members[i];

                i--;

                if (!note.exists)
                    continue;

                if (note.time + note.length >= newTime)
                    continue;

                strumline.removeNote(note);
            }
        }
    }

    /**
     * Returns the note type class associated with the specified `NoteData`.
     * If you're creating a custom note type, make sure to add a case for it here!
     * @param noteData The `NoteData` instance to resolve the class for.
     * @return `Class<Note>`
     */
    public function resolveNoteClass(noteData:NoteData):Class<Note>
    {
        return switch (noteData.kind.type:String)
        {
            case "caution":
                CautionNote;

            case "death":
                DeathNote;

            case "hurt":
                HurtNote;

            default:
                Note;
        }
    }

    /**
     * Creates a note object. Used when `this` `NoteSpawner` doesn't have any available `Note`s when pooling.
     * If you're creating a custom note type, make sure to add a case for it here!
     * @return `Note`
     */
    public function noteFactory(noteData:NoteData):Note
    {
        var noteClass:Class<Note> = resolveNoteClass(noteData);

        return switch (noteClass:Class<Note>)
        {
            case CautionNote:
                new CautionNote(beatDispatcher, noteData);

            case DeathNote:
                new DeathNote(beatDispatcher, noteData);
            
            case HurtNote:
                new HurtNote(beatDispatcher, noteData);

            default:
                new Note(beatDispatcher, noteData);
        }
    }

    public function sustainFactory():Sustain
    {
        return new Sustain();
    }

    public function trailFactory():SustainTrail
    {
        return new SustainTrail();
    }
}