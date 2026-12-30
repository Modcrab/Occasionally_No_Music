// Author: Modcrab

@addField(CScriptSoundSystem)
var modcrab_hasInit : bool;

@addField(CScriptSoundSystem)
var modcrab_nextUnMuteTime : float; // engine time in seconds

@addField(CScriptSoundSystem)
var modcrab_hasScheduledUnMute : bool;

@addField(CScriptSoundSystem)
var modcrab_isExplorationMusicMuted : bool;

@addField(CScriptSoundSystem)
var config_modcrab_muteDurationAfterCombat_max : float; // seconds

@addField(CScriptSoundSystem)
var config_modcrab_muteDurationAfterCombat_min : float; // seconds

@addMethod(CScriptSoundSystem) function Modcrab_Init()
{
	// config
	config_modcrab_muteDurationAfterCombat_max = 25;
	config_modcrab_muteDurationAfterCombat_min = 10;

	modcrab_hasInit = true;
}

@addMethod(CScriptSoundSystem) function Modcrab_Tick()
{
	// init once, first time
	if (!modcrab_hasInit)
		Modcrab_Init();

	// check if something is scheduled, and check if the scheduled time has been met
	if (modcrab_hasScheduledUnMute && theGame.GetEngineTimeAsSeconds() > modcrab_nextUnMuteTime)
	{
		Modcrab_ClearSchedule(false);
		Modcrab_UnMuteDurationIndefinite();
	}
}

@addMethod(CScriptSoundSystem) function Modcrab_OnEnterSoundGameState( enumName : ESoundGameState )
{
	if ( enumName == ESGS_Dialog || enumName == ESGS_DialogNight || enumName == ESGS_Cutscene )
	{
		modcrab_isExplorationMusicMuted = false; // toggle this now so it doesn't trigger a fade out after the dialogue/cutscene
		Modcrab_ClearSchedule(true);
	}
}

@addMethod(CScriptSoundSystem) function Modcrab_OnStopCombatMusic()
{
	// leave some silence after combat, so the exploration music doesn't instantly fade in again 
	Modcrab_MuteDurationAfterCombat();
}

@addMethod(CScriptSoundSystem) function Modcrab_IsExplorationState ( enumName : ESoundGameState ) : bool
{
	// these are the states which we are affecting, in these states we can toggle on and off the music, in other states we let the music play
	return enumName == ESGS_Exploration 
			|| enumName == ESGS_ExplorationNight
			|| enumName == ESGS_Focus
			|| enumName == ESGS_FocusNight
			|| enumName == ESGS_Boat
			|| enumName == ESGS_Underwater
			|| enumName == ESGS_FocusUnderwater;
}

@addMethod(CScriptSoundSystem) function Modcrab_ClearSchedule( log : bool )
{
	modcrab_hasScheduledUnMute = false;

	if (log)
		Modcrab_Log("Clear Schedule");
}

@addMethod(CScriptSoundSystem) function Modcrab_ScheduleUnMute( delay : float)
{
	Modcrab_ClearSchedule(false);

	modcrab_nextUnMuteTime = theGame.GetEngineTimeAsSeconds() + delay;
	modcrab_hasScheduledUnMute = true;

	Modcrab_Log("Schedule UnMute: " + delay + "s (current: " + currentGameState + ") (default: " + defaultGameState + ")");
}

@addMethod(CScriptSoundSystem) function Modcrab_MuteDurationAfterCombat()
{
	Modcrab_SetMuted(true);
	Modcrab_ScheduleUnMute(RandRangeF(config_modcrab_muteDurationAfterCombat_max, config_modcrab_muteDurationAfterCombat_min));
}

@addMethod(CScriptSoundSystem) function Modcrab_UnMuteDurationIndefinite()
{
	Modcrab_SetMuted(false);
	Modcrab_ClearSchedule(true);
}

@addMethod(CScriptSoundSystem) function Modcrab_SetMuted( muted : bool )
{
	modcrab_isExplorationMusicMuted = muted;
	
	// no need to refresh the music if we aren't in an affected state
	if (Modcrab_IsExplorationState(currentGameState) == false)
		return;

	if (modcrab_isExplorationMusicMuted)
	{
		Modcrab_SoundStateForMute();
	}
	else
	{
		// push the current state to unmute
		SoundState( "game_state",  GameStateToString( currentGameState ) );
	}

	//Modcrab_Log("Refresh. Current: " + currentGameState + " Default: " + defaultGameState);
}

@addMethod(CScriptSoundSystem) function Modcrab_SoundStateForMute()
{
	// push an empty state to trigger the mute
	SoundState( "game_state",  "" );
}

@addMethod(CScriptSoundSystem) function Modcrab_Log( str : string )
{
	//theGame.GetGuiManager().ShowNotification(str,,true);
}