package game.levels;

import flixel.FlxG;

import core.Options;
import data.Chart;
import game.notes.Strumline;

using tools.AlignTools;
using tools.ArrayTools;

class FinalDL extends LevelL
{
    override function create():Void
    {
        super.create();
        
        var lastOpponent:Character = opponent;
        opponents.x -= opponent.width * 0.5;

        var opponent:Character = new Character(this, 0.0, 0.0, Character.getConfig("bf-pixel-opponent"));
        opponents.add(opponent);
        oppStrumline.scrollSpeed = 3.3;
        oppStrumline.characters.remove(opponent);
        opponent.setPosition(lastOpponent.x + opponent.width * 0.5, lastOpponent.y);

        oppStrumline.setKeyCount(4);
        oppStrumline.setPosition(160.0 / oppStrumline.keyCount, oppStrumline.downscroll ? FlxG.height - oppStrumline.height - 40.0 : 40.0);

        var customStrumline:Strumline = playField.addStrumline();
        customStrumline.visible = !Options.middlescroll;
        customStrumline.noteData = chart.notes.filter((n:NoteData) -> n.lane == 0.0 && (n.kind?.charIds != null && n.kind?.charIds.contains(1)));
        for (i in 0 ... customStrumline.noteData.length)
        {
            var note:NoteData = customStrumline.noteData[i];
            if (note.direction == 4.0)
                note.direction = 2;
        }
        customStrumline.scrollSpeed = 3.3;
        customStrumline.characters.push(opponent);
        customStrumline.vocals.pushMany(mainVocals, opponentVocals);
        customStrumline.setKeyCount(4);
        customStrumline.setPosition(oppStrumline.getCenterX(), customStrumline.downscroll ? FlxG.height - customStrumline.height - 40.0 : 40.0);
    }

    override function fillOppNoteData():Void
    {
        oppStrumline.noteData = chart.notes.filter((n:NoteData) -> n.lane == 0.0 && (n.kind?.charIds == null || n.kind?.charIds.contains(0)));

        for (i in 0 ... oppStrumline.noteData.length)
        {
            var note:NoteData = oppStrumline.noteData[i];
            if (note.direction == 4.0)
                note.direction = 2;
        }
    }
}