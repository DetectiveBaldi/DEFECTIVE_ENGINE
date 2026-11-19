package data;

import game.HighScore;

@:structInit
class WeekData
{
    public static var list:Array<WeekData> = new Array<WeekData>();

    public var name:String;

    public var difficulty:String;

    public var levels:Array<LevelData>;

    public function new(name:String):Void
    {
        this.name = name;

        this.difficulty = "Normal";

        levels = new Array<LevelData>();
    }

    public function getClassPath():String
    {
        return '${name.split(" ").join("").toLowerCase()}w';
    }
}