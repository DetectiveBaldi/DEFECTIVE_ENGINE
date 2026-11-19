package game.notes;

import haxe.Json;
import haxe.ds.ArraySort;

import openfl.utils.Assets;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.sound.FlxSound;
import flixel.util.FlxDestroyUtil;
import flixel.util.FlxSignal.FlxTypedSignal;

import core.AssetCache;
import core.Options;
import core.Paths;
import data.Chart;
import data.KeyParams;
import game.notes.events.GhostTapEvent;
import game.notes.events.NoteHitEvent;
import game.notes.events.SustainHoldEvent;
import interfaces.IBeatDispatcher;
import music.Conductor;

using StringTools;

using tools.AlignTools;
using tools.ArrayTools;

class Strumline extends FlxTypedSpriteGroup<Strum>
{
    public var beatDispatcher:IBeatDispatcher;

    public var conductor(get, never):Conductor;

    @:noCompletion
    function get_conductor():Conductor
    {
        return beatDispatcher?.conductor;
    }

    public var noteData:Array<NoteData>;

    public var noteIndex:Int;

    public var keyCount:Int;

    public var keyParams:KeyParams;

    public var keysToCheck:Map<Int, Array<Int>>;

    public var keysHeld:Array<Bool>;

    public var strumSpacing(default, set):Float;

    @:noCompletion
    function set_strumSpacing(v:Float):Float
    {   
        strumSpacing = v;

        var j:Int = 0;

        for (i in 0 ... members.length)
        {
            var strum:Strum = members[i];

            if (strum.direction == -1.0)
                continue;

            strum.x += strumSpacing * j;

            j++;
        }

        return strumSpacing;
    }

    public var notes:FlxTypedGroup<Note>;

    public var sustains:FlxTypedGroup<Sustain>;

    public var trails:FlxTypedGroup<SustainTrail>;

    public var onNoteSpawn:FlxTypedSignal<(note:Note)->Void>;

    public var noteHitEvent:NoteHitEvent;

    public var onNoteHit:FlxTypedSignal<(event:NoteHitEvent)->Void>;

    public var onNoteMiss:FlxTypedSignal<(note:Note)->Void>;

    public var onSustainHold:FlxTypedSignal<(event:SustainHoldEvent)->Void>;

    public var sustainHoldEvent:SustainHoldEvent;

    public var onGhostTap:FlxTypedSignal<(event:GhostTapEvent)->Void>;

    public var ghostTapEvent:GhostTapEvent;

    public var hitSound:FlxSound;

    public var missSound:FlxSound;

    public var noteSplashes:FlxTypedGroup<NoteSplash>;

    public var notesToRemove:Array<Note>;

    public var scrollSpeed:Float;

    public var downscroll(get, never):Bool;

    @:noCompletion
    function get_downscroll():Bool
    {
        return Options.downscroll;
    }

    public var botplay:Bool;

    public var characters:Array<Character>;

    public var spectators:Array<Character>;

    public var charList:Array<Character>;

    public var vocals:Array<FlxSound>;

    public function new(beatDispatcher:IBeatDispatcher, keyCount:Int):Void
    {
        super();

        this.beatDispatcher = beatDispatcher;

        noteData = new Array<NoteData>();

        noteIndex = 0;

        this.keyCount = keyCount;

        keyParams = KeyParams.build(Json.parse(Assets.getText(Paths.json(Paths.data('data/KeyParams/${keyCount}k')))));

        keysToCheck = new Map<Int, Array<Int>>();

        getKeysToCheck();

        keysHeld = new Array<Bool>();

        getKeysHeld();

        regenStrums();

        notes = new FlxTypedGroup<Note>();

        sustains = new FlxTypedGroup<Sustain>();

        trails = new FlxTypedGroup<SustainTrail>();

        onNoteSpawn = new FlxTypedSignal<(note:Note)->Void>();

        noteHitEvent = new NoteHitEvent();

        onNoteHit = new FlxTypedSignal<(event:NoteHitEvent)->Void>();

        onNoteMiss = new FlxTypedSignal<(note:Note)->Void>();

        onSustainHold = new FlxTypedSignal<(event:SustainHoldEvent)->Void>();

        sustainHoldEvent = new SustainHoldEvent();

        onGhostTap = new FlxTypedSignal<(event:GhostTapEvent)->Void>();

        ghostTapEvent = new GhostTapEvent();

        if (Options.hitSoundVolume != 0.0)
            hitSound = FlxG.sound.create(AssetCache.getSound("game/GameState/hit")).setup(Options.hitSoundVolume);

        for (i in 0 ... 3)
            AssetCache.getSound('game/GameState/miss-${i}');

        missSound = FlxG.sound.create(AssetCache.getSound("game/GameState/miss-0"));

        if (Options.noteSplashOpacity != 0.0)
        {
            AssetCache.getGraphic("game/notes/NoteSplash/default");
        
            noteSplashes = new FlxTypedGroup<NoteSplash>();
        }

        notesToRemove = new Array<Note>();

        charList = new Array<Character>();

        scrollSpeed = 1.0;

        botplay = true;

        characters = new Array<Character>();

        spectators = new Array<Character>();

        vocals = new Array<FlxSound>();
    }

    override function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (notes.exists && notes.active)
            notes.update(elapsed);

        if (sustains.exists && sustains.active)
            sustains.update(elapsed);

        if (trails.exists && trails.active)
            trails.update(elapsed);

        if (botplay)
        {
            for (i in 0 ... notes.members.length)
            {
                var note:Note = notes.members[i];

                if (!note.skipHit && note.isHittable())
                    noteHit(note);
            }
        }
        else
        {
            for (k => v in keysToCheck)
            {
                var direction:Int = k;

                var keys:Array<Int> = v;

                @:privateAccess
                {
                    if (FlxG.keys.checkKeyArrayState(keys, PRESSED))
                        keysHeld[direction] = true;

                    if (FlxG.keys.checkKeyArrayState(keys, JUST_RELEASED))
                    {
                        keysHeld[direction] = false;

                        var strum:Strum = getStrum(direction);

                        strum.animation.play('${convertDirectionToAnim(direction).toLowerCase()}Static');
                    }
                    
                    if (FlxG.keys.checkKeyArrayState(keys, JUST_PRESSED))
                    {
                        var strum:Strum = getStrum(direction);

                        strum.animation.play('${convertDirectionToAnim(direction).toLowerCase()}Press');

                        var notesInDirection:Array<Note> = notes.members.filter((note:Note) -> note.direction == direction && note.isHittable());

                        #if SPAM_INPUTS
                        var notesToHit:Array<Note> = notesInDirection;
                        #else
                        var note:Note = notesInDirection.first((note:Note) -> !note.skipHit);

                        if (note == null)
                            note = notesInDirection[0];

                        var notesToHit:Array<Note> = notesInDirection.filter((loopNote:Note) -> loopNote.time == note.time);
                        #end

                        if (notesToHit.length == 0)
                            ghostTap(strum.direction);
                        else
                        {
                            for (i in 0 ... notesToHit.length)
                            {
                                var loopNote:Note = notesToHit[i];

                                noteHit(loopNote);
                            }
                        }
                    }
                }
            }
        }

        for (i in 0 ... notes.members.length)
        {
            var note:Note = notes.members[i];

            var isHoldingNote:Bool = isHoldingNote(note);

            if (note.isSustain && !note.finishedSustain)
            {
                if (isHoldingNote)
                {
                    note.unholdTime = Math.max(0.0, note.unholdTime - 1000.0 * elapsed);

                    holdSustainNote(note, note.sustain);
                }

                if (note.status != IDLE && conductor.time >= note.time + note.length)
                    finishSustainNote(note);
            }

            if (note.isSustain)
            {
                var trail:SustainTrail = note.trail;

                var strum:Strum = getStrum(note.direction);

                if (note.finishedSustain && (note.status == HIT ? trail.y < strum.y + strum.height * 0.5 : trail.y < -trail.height))
                    notesToRemove.push(note);
            }
            else
            {
                if (note.status == MISS && note.y < -note.height)
                    notesToRemove.push(note);
            }

            var hasMissed:Bool = conductor.time > note.time + Rating.latestTiming;

            if (note.status == IDLE && hasMissed)
                noteMiss(note);

            if (note.isSustain && !note.finishedSustain)
            {
                if (!isHoldingNote)
                {
                    if (note.status == HIT)
                    {
                        resizeSustainNote(note);

                        note.status = FAILING;
                    }
                    
                    if (note.status == FAILING)
                    {
                        setStrumActive(note.direction, true);

                        note.unholdTime += 1000.0 * elapsed;

                        if (note.unholdTime >= 500.0)
                            noteMiss(note);
                    }
                }
            }
        }

        if (noteSplashes != null && noteSplashes.exists && noteSplashes.active)
            noteSplashes.update(elapsed);

        for (i in 0 ... notesToRemove.length)
        {
            var note:Note = notesToRemove[i];

            removeNote(note);
        }

        notesToRemove.resize(0);
    }

    override function draw():Void
    {
        super.draw();

        if (sustains.exists && sustains.visible)
            sustains.draw();

        if (trails.exists && trails.visible)
            trails.draw();

        if (notes.exists && notes.visible)
            notes.draw();

        if (noteSplashes != null && noteSplashes.exists && noteSplashes.visible)
            noteSplashes.draw();
    }

    override function destroy():Void
    {
        super.destroy();

        keysToCheck = null;

        keysHeld = null;

        notes.destroy();

        sustains.destroy();

        trails.destroy();

        noteSplashes?.destroy();

        onNoteSpawn = cast FlxDestroyUtil.destroy(onNoteSpawn);

        onNoteHit = cast FlxDestroyUtil.destroy(onNoteHit);

        onNoteMiss = cast FlxDestroyUtil.destroy(onNoteMiss);

        onGhostTap = cast FlxDestroyUtil.destroy(onGhostTap);

        vocals = null;
    }

    public function setKeyCount(v:Int):Void
    {
        keyCount = v;

        keyParams = KeyParams.build(Json.parse(Assets.getText(Paths.json(Paths.data('data/KeyParams/${keyCount}k')))));

        getKeysToCheck();

        getKeysHeld();

        regenStrums();
    }

    public function convertDirectionToAnimIndex(direction:Int, base4:Bool = false):Int
    {
        direction %= keyCount;

        var i:Int = Note.DIRECTIONS.indexOf(keyParams.keys[direction]);

        if (base4)
            return Note.DIRECTIONS_BASE_4[i];

        return i;
    }

    public function convertDirectionToAnim(direction:Int, base4:Bool = false):String
    {
       return Note.DIRECTIONS[convertDirectionToAnimIndex(direction, base4)];
    }

    public function getKeysToCheck():Map<Int, Array<Int>>
    {
        keysToCheck.clear();

        var controls:Array<Array<Int>> = Options.noteKeybinds.exists(keyCount) ? Options.noteKeybinds[keyCount] : keyParams.controls;

        for (i in 0 ... controls.length)
        {
            var control:Array<Int> = controls[i];

            var copy:Array<Int> = control.copy();

            copy.remove(-1);

            keysToCheck[i] = copy;
        }

        return keysToCheck;
    }

    public function getKeysHeld():Array<Bool>
    {
        keysHeld.resize(0);

        for (i in 0 ... keyCount)
            keysHeld.push(false);

        return keysHeld;
    }

    public function strumFactory():Strum
    {
        return new Strum();
    }

    public function sortStrums(a:Strum, b:Strum):Int
    {
        if (a.direction > b.direction)
            return 1;

        if (a.direction < b.direction)
            return -1;

        return 0;
    }

    public function getStrum(direction:Int):Strum
    {
        direction %= keyCount;

        var value:Strum = members.first((strum:Strum) -> strum.direction == direction);

        if (value == null)
            value = members[0];

        return value;
    }

    public function setStrumActive(direction:Int, active:Bool):Void
    {
        var strum:Strum = getStrum(direction);

        strum.active = active;

        if (!active)
            strum.animation.finish();
    }

    public function isStrumAvailable(direction:Int):Bool
    {
        for (i in 0 ... notes.members.length)
        {
            var note:Note = notes.members[i];

            if (note.direction == direction && note.status == HIT)
                return false;
        }

        return true;
    }

    public function regenStrums():Void
    {
        for (i in 0 ... members.length)
        {
            var strum:Strum = members[i];

            strum.direction = -1;

            strum.kill();
        }
        
        var strumScale:Float = keyParams.strumScale;

        for (i in 0 ... keyCount)
        {
            var strum:Strum = recycle(null, strumFactory);

            strum.direction = i;

            if (strum.frames == null)
            {
                strum.frames = strum.getStrumFrames();

                strum.addAnimations();
            }

            strum.animation.play('${convertDirectionToAnim(strum.direction).toLowerCase()}Static');

            add(strum);
        }

        ArraySort.sort(members, sortStrums);

        for (i in 0 ... members.length)
        {
            var strum:Strum = members[i];

            strum.scale.set(strumScale, strumScale);

            var hitboxScale:Float = 160.0 * strumScale;

            strum.setSize(hitboxScale, hitboxScale);

            strum.centerOffsets();

            strum.setPosition(x, y);
        }

        strumSpacing = keyParams.strumSpacing;
    }

    public function qNoteRemove(note:Note):Void
    {
        notesToRemove.push(note);

        removeNoteFromCharacters(note);
    }

    public function noteHit(note:Note):Void
    {
        addNoteToCharacters(note);

        noteHitEvent.reset(note);

        onNoteHit.dispatch(noteHitEvent);

        note.status = HIT;

        note.playHitSound = noteHitEvent.playHitSound;

        note.playSplash = noteHitEvent.playSplash;
        
        if (!botplay)
        {
            var strum:Strum = note.strum;

            strum.animation.play('${convertDirectionToAnim(note.direction).toLowerCase()}Confirm', true);
        }

        if (note.playHitSound)
            playHitSound();

        if (note.isSustain)
            resizeSustainNote(note);
        else
        {
            qNoteRemove(note);

            if (note.playSplash)
                playSplash(note);
        }
        
        setStrumActive(note.direction, !note.isSustain);

        playCharSingAnims(note, note.direction, false, note.isSustain);

        setVocalsVolume(1.0);
    }

    public function noteMiss(note:Note):Void
    {
        onNoteMiss.dispatch(note);

        note.status = MISS;

        removeNoteFromCharacters(note);

        if (note.skipHit)
            return;

        playCharSingAnims(note, note.direction, true, false);

        setVocalsVolume(0.0);

        playMissSound();
    }

    public function removeNote(note:Note):Void
    {
        notes.members.remove(note);

        note.kill();

        var sustain:Sustain = note.sustain;

        if (sustain != null)
        {
            sustains.members.remove(sustain);

            sustain.kill();

            var trail:SustainTrail = note.trail;

            trails.members.remove(trail);

            trail.kill();
        }
    }

    public function resizeSustainNote(note:Note):Void
    {
        note.renderLength += note.renderTime - conductor.time;

        note.renderTime = conductor.time;
    }

    public function isHoldingNote(note:Note):Bool
    {
        if (!note.isSustain || (note.status != HIT && note.status != FAILING))
            return false;

        if (botplay)
            return true;

        return keysHeld[note.direction];
    }

    public function holdSustainNote(note:Note, sustain:Sustain):Void
    {
        sustainHoldEvent.reset(note, sustain);

        onSustainHold.dispatch(sustainHoldEvent);

        if (!botplay)
        {
            var strum:Strum = note.strum;
        
            strum.animation.play('${convertDirectionToAnim(note.direction).toLowerCase()}Confirm', true);
            
            setStrumActive(note.direction, false);
        }
        
        note.status = HIT;

        playCharSingAnims(note, note.direction, false, true);

        setVocalsVolume(1.0);
    }

    public function finishSustainNote(note:Note):Void
    {
        if (note.finishedSustain)
            return;

        note.finishedSustain = true;

        setStrumActive(note.direction, true);

        removeNoteFromCharacters(note);

        if (note.status == HIT)
        {
            if (note.playSplash)
                playSplash(note);
        }
        else
        {
            if (note.status != MISS)
                noteMiss(note);
        }
        
        if (isCharacterAvailable(note))
            setCharAnimsActive(note, true);
    }

    public function ghostTap(direction:Int):Void
    {
        ghostTapEvent.reset(direction);

        onGhostTap.dispatch(ghostTapEvent);

        if (!ghostTapEvent.ghostTapping)
        {
            playMissSound();

            playCharSingAnims(null, direction, true, false);

            setVocalsVolume(0.0);
        }
    }

    public function playHitSound():Void
    {
        hitSound.play(true);   
    }

    public function playMissSound():Void
    {
        missSound.load(AssetCache.getSound('game/GameState/miss-${FlxG.random.int(0, 2)}')).setup(0.15);

        missSound.play();
    }

    public function splashFactory():NoteSplash
    {
        return new NoteSplash();
    }

    public function playSplash(note:Note):Void
    {
        var splash:NoteSplash = null;

        for (i in 0 ... noteSplashes.members.length)
        {
            var loopSplash:NoteSplash = noteSplashes.members[i];

            if (!loopSplash.exists)
            {
                splash = loopSplash;

                break;
            }
        }

        if (splash == null)
        {
            splash = splashFactory();

            splash.frames = splash.getSplashFrames();

            splash.addAnimations();

            noteSplashes.add(splash);
        }

        noteSplashes.remove(splash, true);

        noteSplashes.add(splash);

        splash.revive();

        splash.alpha = Options.noteSplashOpacity;

        var strumScale:Float = keyParams.strumScale;

        splash.scale.x = strumScale;

        splash.scale.y = strumScale;

        splash.updateHitbox();

        splash.centerTo(note.strum);

        splash.play(convertDirectionToAnimIndex(note.direction), note.isSustain);
    }

    public function getCharList(note:Note):Array<Character>
    {
        charList.resize(0);

        if (note?.kind?.noAnimation)
            return charList;

        var charsToPull:Array<Character> = characters;

        if (note?.kind?.specSing)
            charsToPull = spectators;

        if (note?.kind?.charIds != null)
        {
            charList.resize(0);
            
            for (i in 0 ... note.kind.charIds.length)
            {
                var id:Int = note.kind.charIds[i];

                var char:Character = charsToPull[id] ?? charsToPull[0];

                if (!charList.contains(char))
                    charList.push(char);
            }
        }
        else
        {
            for (i in 0 ... charsToPull.length)
                charList.push(charsToPull[i]);
        }

        return charList;
    }

    // TODO: Run more tests! 
    public function playCharSingAnims(note:Note, direction:Int, miss:Bool, hold:Bool):Void
    {
        getCharList(note);

        if (note?.kind?.noAnimation)
            return;

        var animSuffix:String = "";

        if (note?.kind?.altAnimation)
            animSuffix += "-alt";

        var dir:String = convertDirectionToAnim(direction, true);

        var animToPlay:String = 'Sing${dir.toUpperCase()}';

        if (miss)
            animToPlay += "MISS";

        var animWithSuffix:String = animToPlay + animSuffix;

        var dir:String = convertDirectionToAnim(direction, true);

        for (i in 0 ... charList.length)
        {
            var character:Character = charList[i];

            if (character.skipSing)
                continue;

            if (!character.animation.exists(animToPlay) && !character.animation.exists(animWithSuffix))
                continue;

            character.holdTimer = 0.0;

            if (!miss)
            {
                var name:String = character.animation.name.toLowerCase();

                if (name.contains("sing") && !name.contains("miss"))
                {
                    if (character.animation.paused)
                        continue;
                }
            }

            if (hold && character.animation.name.contains(dir))
            {
                character.strumline = this;

                continue;
            }

            character.strumline = this;

            if (character.animation.exists(animWithSuffix))
                character.animation.play(animWithSuffix, true);
            else
                character.animation.play(animToPlay, true);

            setCharAnimsActive(note, !hold);
        }
    }

    public function setCharAnimsActive(note:Note, active:Bool):Void
    {
        getCharList(note);

        for (i in 0 ... charList.length)
        {
            if (note?.kind?.noAnimation)
                continue;

            var character:Character = charList[i];

            if (character.skipSing)
                continue;

            if (active)
                character.animation.resume();
            else
                character.animation.pause();
        }
    }

    public function addNoteToCharacters(note:Note):Void
    {
        getCharList(note);

        for (i in 0 ... charList.length)
        {
            var character:Character = charList[i];

            character.notes.push(note);
        }
    }

    public function removeNoteFromCharacters(note:Note):Void
    {
        getCharList(note);

        for (i in 0 ... charList.length)
        {
            var character:Character = charList[i];

            character.notes.remove(note);
        }
    }

    public function isCharacterAvailable(note:Note):Bool
    {
        getCharList(note);

        var character:Character = charList[0];

        if (character.notes.length == 0)
            return true;

        return false;
    }

    public function setVocalsVolume(volume:Float):Void
    {
        for (i in 0 ... vocals.length)
        {
            var sound:FlxSound = vocals[i];

            if (sound != null)
                sound.volume = volume;
        }
    }
}