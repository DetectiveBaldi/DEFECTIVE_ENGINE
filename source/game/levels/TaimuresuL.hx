package game.levels;

import flixel.FlxG;

import data.Chart.NoteData;

class TaimuresuL extends LevelL
{
    override function create():Void
    {
        super.create();

        changeKeyCount(20);
    }

    override function loadChart():Void
    {
        super.loadChart();

        chart.keyCount = 20;

        for (i in 0 ... chart.notes.length)
        {
            var note:NoteData = chart.notes[i];

            note.direction = FlxG.random.int(0, 19);
        }
    }

    public function changeKeyCount(keyCount:Int):Int
    {
        oppStrumline.setKeyCount(keyCount);

        playField.setOppStrumlinePos(keyCount);

        plrStrumline.setKeyCount(keyCount);
        
        playField.setPlrStrumlinePos(keyCount);
        
        return keyCount;
    }
}