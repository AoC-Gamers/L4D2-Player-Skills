// Private detector ownership: smoker
#define L4D2_SKILLS_SMOKER_TONGUECUT_CONFIRM_TIME 0.3
#define L4D2_SKILLS_SMOKER_BREAK_NONE 0
#define L4D2_SKILLS_SMOKER_BREAK_SHOT 1
#define L4D2_SKILLS_SMOKER_BREAK_CUT 2
#define L4D2_SKILLS_SMOKER_BREAK_CHAINSAW 3
#define L4D2_SKILLS_DMG_CHAINSAW DMG_DISSOLVE

void Detect_HandleSmokerDeath(SkillsDeathObservation observation, int victim, int attacker, bool shouldEmitSiLifeKill)
{
	int pinvictim = Detect_GetSmokerVictimFromState(victim);
	int trackedVictim = g_DetectSmoker[victim].victim;
	bool ownsTrackedVictim = IsValidSurvivor(attacker) && trackedVictim == attacker;
	bool isVictimKiller = IsValidSurvivor(attacker) && (pinvictim == attacker || ownsTrackedVictim);
	bool emitSpecialClearByKill = false;
	bool emitSelfClear = false;
	bool dragging = g_DetectSmoker[victim].dragging;

	if (g_DetectSmoker[victim].pendingReleaseTimer != null)
	{
		emitSelfClear = IsValidSurvivor(attacker)
			&& g_DetectSmoker[victim].pendingVictimUserid == GetClientUserId(attacker);
	}
	else if (isVictimKiller && (g_DetectSmoker[victim].reached || dragging || ownsTrackedVictim))
	{
		emitSelfClear = true;
	}
	else if (IsValidSurvivor(attacker) && IsValidSurvivor(pinvictim) && attacker != pinvictim)
	{
		emitSpecialClearByKill = true;
	}

	if (emitSelfClear)
	{
		int eventId = Skills_CreateEvent(L4D2Skill_SmokerSelfClear);
		int eventIndex = Skills_GetEventIndex(eventId);
		if (eventIndex != -1)
		{
			g_SkillEvents[eventIndex].actor.Capture(attacker);
			g_SkillEvents[eventIndex].victim.Capture(victim);
			g_SkillEvents[eventIndex].damageScope = L4D2SkillDamageScope_SkillWindow;
			g_SkillEvents[eventIndex].withShove = false;
			g_SkillEvents[eventIndex].actorWeaponId = Detect_GetSiLifeWeaponIdByAttacker(victim, attacker);
			g_SkillEvents[eventIndex].damage = Detect_GetSiLifeDamageByAttacker(victim, attacker);
			g_SkillEvents[eventIndex].actorDamage = g_SkillEvents[eventIndex].damage;
			g_SkillEvents[eventIndex].shots = Detect_GetSiLifeShotsByAttacker(victim, attacker);
			g_SkillEvents[eventIndex].headshot = Detect_ResolveHeadshot(victim, attacker, observation.headshot);
			g_SkillEvents[eventIndex].timeA = g_DetectSmoker[victim].reached ? 0.0 : -1.0;
			Detect_WriteSiTrackAssistsToEventAsSkillWindow(eventIndex, victim, attacker);

			Action result = API_FireSkillDetected(eventId, L4D2Skill_SmokerSelfClear);
			if (result < Plugin_Handled)
			{
				Announce_Skill(eventId);
			}
		}

		Detect_MarkSiLifeKillSuppressed(victim);
	}
	else if (emitSpecialClearByKill)
	{
		Detect_EmitSpecialClear(attacker, victim, false, true, observation.headshot);
		Detect_MarkSiLifeKillSuppressed(victim);
	}
	Detect_ClearPinStateByAttacker(victim);
	Detect_ResetSmoker(victim);
	if (shouldEmitSiLifeKill && !g_bDetectSuppressSiLifeKill[victim])
	{
		Detect_EmitSiLifeKill(victim, attacker);
	}
	Detect_ResetSiLifeKillTrack(victim);
}

bool Detect_IsTongueReleaseShove(SkillsTongueRelease release)
{
	return release == SkillsTongueRelease_SmokerShoved || release == SkillsTongueRelease_SurvivorShoved;
}

int Detect_ResolveSmokerTongueBreakReason(int activeWeaponId, int damageType)
{
	if (damageType & L4D2_SKILLS_DMG_CHAINSAW)
	{
		return L4D2_SKILLS_SMOKER_BREAK_CHAINSAW;
	}

	if (damageType & (DMG_BULLET | DMG_BUCKSHOT))
	{
		return L4D2_SKILLS_SMOKER_BREAK_SHOT;
	}

	if (damageType & (DMG_SLASH | DMG_CLUB))
	{
		if (activeWeaponId == view_as<int>(L4D2WeaponId_Chainsaw))
		{
			return L4D2_SKILLS_SMOKER_BREAK_CHAINSAW;
		}
		return L4D2_SKILLS_SMOKER_BREAK_CUT;
	}

	return L4D2_SKILLS_SMOKER_BREAK_NONE;
}

void Detect_EmitSmokerTongueCut(int survivor, int smoker, int reason = 0, int weaponId = WEPID_NONE)
{
	if (!IsValidSurvivor(survivor) || !IsValidZombieClass(smoker, L4D2ZombieClass_Smoker))
	{
		return;
	}

	int eventId = Skills_CreateEvent(L4D2Skill_SmokerTongueCut);
	int eventIndex = Skills_GetEventIndex(eventId);
	if (eventIndex == -1)
	{
		return;
	}

	g_SkillEvents[eventIndex].actor.Capture(survivor);
	g_SkillEvents[eventIndex].victim.Capture(smoker);
	g_SkillEvents[eventIndex].reason = reason;
	g_SkillEvents[eventIndex].actorWeaponId = weaponId != WEPID_NONE ? weaponId : Skills_GetClientActiveWeaponId(survivor);

	Action result = API_FireSkillDetected(eventId, L4D2Skill_SmokerTongueCut);
	if (result < Plugin_Handled)
	{
		Announce_Skill(eventId);
	}
}

Action Detect_TimerFinalizeSmokerTongueCut(Handle timer, any context)
{
	int smokerUserId = Detect_ReadDeferredClientUserId(view_as<DataPack>(context));
	if (smokerUserId <= 0)
	{
		return Plugin_Stop;
	}

	if (!Skills_IsRoundLive())
	{
		return Plugin_Stop;
	}

	int smoker = GetClientOfUserId(smokerUserId);
	if (!IsValidZombieClass(smoker, L4D2ZombieClass_Smoker) || g_DetectSmoker[smoker].pendingReleaseTimer != timer)
	{
		return Plugin_Stop;
	}

	int victim = GetClientOfUserId(g_DetectSmoker[smoker].pendingVictimUserid);
	SkillsTongueRelease release = g_DetectSmoker[smoker].pendingRelease;
	int reason = g_DetectSmoker[smoker].pendingTongueCutReason;
	int weaponId = g_DetectSmoker[smoker].pendingTongueCutWeaponId;
	Detect_ResetSmoker(smoker);
	if (release == SkillsTongueRelease_TongueHurt || release == SkillsTongueRelease_Unknown)
	{
		Detect_EmitSmokerTongueCut(victim, smoker, reason, weaponId);
	}
	return Plugin_Stop;
}

int Detect_GetSmokerVictimFromState(int smoker)
{
	if (!IsValidZombieClass(smoker, L4D2ZombieClass_Smoker))
	{
		return 0;
	}

	int victim = GetInfectedVictim(smoker);
	if (IsValidSurvivor(victim))
	{
		return victim;
	}

	victim = g_DetectSmoker[smoker].victim;
	return IsValidSurvivor(victim) ? victim : 0;
}

int Detect_FindSmokerByVictim(int victim)
{
	if (!IsValidSurvivor(victim))
	{
		return 0;
	}

	int smoker = Detect_GetCurrentPinnedAttacker(victim);
	if (IsValidZombieClass(smoker, L4D2ZombieClass_Smoker) && Detect_GetSmokerVictimFromState(smoker) == victim)
	{
		return smoker;
	}

	smoker = g_DetectPinRegistry.smokerOwnerByVictim[victim];
	if (IsValidZombieClass(smoker, L4D2ZombieClass_Smoker) && Detect_GetSmokerVictimFromState(smoker) == victim)
	{
		return smoker;
	}

	smoker = L4D_GetAttackerSmoker(victim);
	if (IsValidZombieClass(smoker, L4D2ZombieClass_Smoker) && Detect_GetSmokerVictimFromState(smoker) == victim)
	{
		return smoker;
	}

	return 0;
}

void Detect_EventChokeStart(Event event)
{
	if (!Skills_IsEnabled())
	{
		return;
	}

	int smoker = GetClientOfUserId(event.GetInt("userid"));
	int victim = GetClientOfUserId(event.GetInt("victim"));
	if (!IsValidZombieClass(smoker, L4D2ZombieClass_Smoker) || !IsValidSurvivor(victim))
	{
		return;
	}

	g_DetectSmoker[smoker].victim = victim;
	g_DetectPinRegistry.smokerOwnerByVictim[victim] = smoker;
	g_DetectSmoker[smoker].reached = true;
	g_DetectSmoker[smoker].dragging = false;
	g_fDetectSpecialClearTimeA[smoker] = GetGameTime();

	if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear choke_start. smoker=%d victim=%d pin_victim=%d timeA=%.3f",
			smoker,
			victim,
			g_DetectPinRegistry.pinnedVictimByAttacker[smoker],
			g_fDetectSpecialClearTimeA[smoker]);
	}
}

void Detect_EventDragBegin(Event event)
{
	if (!Skills_IsEnabled())
	{
		return;
	}

	int smoker = GetClientOfUserId(event.GetInt("userid"));
	int victim = GetClientOfUserId(event.GetInt("subject"));
	if (!IsValidZombieClass(smoker, L4D2ZombieClass_Smoker) || !IsValidSurvivor(victim))
	{
		return;
	}

	g_DetectSmoker[smoker].victim = victim;
	g_DetectPinRegistry.smokerOwnerByVictim[victim] = smoker;
	g_DetectSmoker[smoker].dragging = true;

	if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear drag_begin. smoker=%d victim=%d reached=%d dragging=%d pin_victim=%d",
			smoker,
			victim,
			g_DetectSmoker[smoker].reached ? 1 : 0,
			g_DetectSmoker[smoker].dragging ? 1 : 0,
			g_DetectPinRegistry.pinnedVictimByAttacker[smoker]);
	}
}

void Detect_EventDragEnd(Event event)
{
	if (!Skills_IsEnabled())
	{
		return;
	}

	int smoker = GetClientOfUserId(event.GetInt("userid"));
	int victim = GetClientOfUserId(event.GetInt("subject"));
	if (!IsValidZombieClass(smoker, L4D2ZombieClass_Smoker) || !IsValidSurvivor(victim))
	{
		return;
	}

	g_DetectSmoker[smoker].dragging = false;

	if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear drag_end. smoker=%d victim=%d reached=%d dragging=%d pin_victim=%d",
			smoker,
			victim,
			g_DetectSmoker[smoker].reached ? 1 : 0,
			g_DetectSmoker[smoker].dragging ? 1 : 0,
			g_DetectPinRegistry.pinnedVictimByAttacker[smoker]);
	}
}

void Detect_EventChokeStopped(Event event)
{
	if (!Skills_IsEnabled())
	{
		return;
	}

	int stopper = GetClientOfUserId(event.GetInt("userid"));
	int victim = GetClientOfUserId(event.GetInt("victim"));
	int smoker = GetClientOfUserId(event.GetInt("smoker"));
	SkillsTongueRelease release = view_as<SkillsTongueRelease>(event.GetInt("release_type"));
	if (!IsValidSurvivor(victim) || !IsValidZombieClass(smoker, L4D2ZombieClass_Smoker))
	{
		return;
	}

	if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear choke_stopped. stopper=%d victim=%d smoker=%d pin_victim=%d timeA=%.3f",
			stopper,
			victim,
			smoker,
			g_DetectPinRegistry.pinnedVictimByAttacker[smoker],
			g_fDetectSpecialClearTimeA[smoker]);
	}

	if (stopper != victim && IsValidSurvivor(stopper))
	{
		float now = GetGameTime();
		int eventId = Skills_CreateEvent(L4D2Skill_SpecialPinClear);
		int eventIndex = Skills_GetEventIndex(eventId);
		if (eventIndex != -1)
		{
			g_SkillEvents[eventIndex].actor.Capture(stopper);
			g_SkillEvents[eventIndex].victim.Capture(smoker);
			g_SkillEvents[eventIndex].zombieClass = L4D2ZombieClass_Smoker;
			g_SkillEvents[eventIndex].timeA = g_fDetectSpecialClearTimeA[smoker] >= 0.0 ? (now - g_fDetectSpecialClearTimeA[smoker]) : -1.0;
			g_SkillEvents[eventIndex].timeB = g_fDetectSpecialClearTimeB[smoker] >= 0.0 ? (now - g_fDetectSpecialClearTimeB[smoker]) : -1.0;
			g_SkillEvents[eventIndex].withShove = Detect_IsTongueReleaseShove(release);
			g_SkillEvents[eventIndex].pinVictim.Capture(victim);

			Skills_Debug(PlayerSkillsDebug_Detect,
				"SpecialClear emit payload. clearer=%d pinner=%d class=%d pinvictim=%d release_type=%d headshot=%d timeA=%.3f timeB=%.3f source=choke_stopped",
				stopper,
				smoker,
				L4D2ZombieClass_Smoker,
				victim,
				release,
				g_SkillEvents[eventIndex].headshot ? 1 : 0,
				g_SkillEvents[eventIndex].timeA,
				g_SkillEvents[eventIndex].timeB);

			Action clearResult = API_FireSkillDetected(eventId, L4D2Skill_SpecialPinClear);
			if (clearResult < Plugin_Handled)
			{
				Announce_Skill(eventId);
			}
		}
	}

	Detect_ClearPinStateByAttacker(smoker);
	Detect_ResetSmoker(smoker);
	Detect_ClearSmokerVictim(victim);
}

void Detect_EventTonguePullStopped(Event event)
{
	if (!Skills_IsEnabled())
	{
		return;
	}

	int stopper = GetClientOfUserId(event.GetInt("userid"));
	int victim = GetClientOfUserId(event.GetInt("victim"));
	if (!IsValidSurvivor(victim))
	{
		return;
	}

	int smokerUserid = event.GetInt("smoker");
	int smoker = smokerUserid > 0 ? GetClientOfUserId(smokerUserid) : Detect_FindSmokerByVictim(victim);
	if (!IsValidZombieClass(smoker, L4D2ZombieClass_Smoker))
	{
		return;
	}

	SkillsTongueRelease release = view_as<SkillsTongueRelease>(event.GetInt("release_type"));
	bool withShove = Detect_IsTongueReleaseShove(release)
		|| (release == SkillsTongueRelease_Unknown && stopper == victim && g_DetectSmoker[smoker].shoved);
	int stopperWeaponId = Skills_GetClientActiveWeaponId(stopper);
	int breakReason = withShove ? L4D2_SKILLS_SMOKER_BREAK_NONE
		: Detect_ResolveSmokerTongueBreakReason(stopperWeaponId, event.GetInt("damage_type"));

	bool hasReachedSmoker = g_DetectSmoker[smoker].reached || L4D_HasReachedSmoker(victim);
	if (hasReachedSmoker)
	{
		g_DetectSmoker[smoker].reached = true;
	}

	if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear tongue_pull_stopped. stopper=%d victim=%d smoker=%d reached=%d shoved=%d pinvictim=%d pinnerByVictim=%d",
			stopper,
			victim,
			smoker,
			hasReachedSmoker ? 1 : 0,
			withShove,
			g_DetectPinRegistry.pinnedVictimByAttacker[smoker],
			g_DetectPinRegistry.pinnerByVictim[victim]);
	}

	if (stopper == victim && withShove)
	{
		int eventId = Skills_CreateEvent(L4D2Skill_SmokerSelfClear);
		int eventIndex = Skills_GetEventIndex(eventId);
		if (eventIndex != -1)
		{
			g_SkillEvents[eventIndex].actor.Capture(victim);
			g_SkillEvents[eventIndex].victim.Capture(smoker);
			g_SkillEvents[eventIndex].withShove = true;
			g_SkillEvents[eventIndex].damageScope = L4D2SkillDamageScope_SkillWindow;
			g_SkillEvents[eventIndex].reason = breakReason;
			g_SkillEvents[eventIndex].timeA = -1.0;
			Detect_WriteSiTrackAssistsToEventAsSkillWindow(eventIndex, smoker, victim);

			Action result = API_FireSkillDetected(eventId, L4D2Skill_SmokerSelfClear);
			if (result < Plugin_Handled)
			{
				Announce_Skill(eventId);
			}
		}
	}
	else if (stopper == victim && !hasReachedSmoker)
	{
		g_DetectSmoker[smoker].victim = victim;
		g_DetectSmoker[smoker].pendingVictimUserid = GetClientUserId(victim);
		g_DetectSmoker[smoker].pendingRelease = release;
		g_DetectSmoker[smoker].pendingTongueCutReason = breakReason;
		g_DetectSmoker[smoker].pendingTongueCutWeaponId = stopperWeaponId;
		Detect_ClearPinStateByAttacker(smoker);
		g_DetectPinRegistry.smokerOwnerByVictim[victim] = 0;
		g_DetectSmoker[smoker].pendingReleaseTimer = Detect_QueueClientTimer(L4D2_SKILLS_SMOKER_TONGUECUT_CONFIRM_TIME,
			Detect_TimerFinalizeSmokerTongueCut, GetClientUserId(smoker), TIMER_FLAG_NO_MAPCHANGE);
		return;
	}
	else if (stopper != victim && IsValidSurvivor(stopper))
	{
		float now = GetGameTime();
		int eventId = Skills_CreateEvent(L4D2Skill_SpecialPinClear);
		int eventIndex = Skills_GetEventIndex(eventId);
		if (eventIndex != -1)
		{
			g_SkillEvents[eventIndex].actor.Capture(stopper);
			g_SkillEvents[eventIndex].victim.Capture(smoker);
			g_SkillEvents[eventIndex].zombieClass = L4D2ZombieClass_Smoker;
			g_SkillEvents[eventIndex].timeA = g_fDetectSpecialClearTimeA[smoker] >= 0.0 ? (now - g_fDetectSpecialClearTimeA[smoker]) : -1.0;
			g_SkillEvents[eventIndex].timeB = g_fDetectSpecialClearTimeB[smoker] >= 0.0 ? (now - g_fDetectSpecialClearTimeB[smoker]) : -1.0;
			g_SkillEvents[eventIndex].withShove = withShove;
			g_SkillEvents[eventIndex].reason = breakReason;
			g_SkillEvents[eventIndex].pinVictim.Capture(victim);

			Action clearResult = API_FireSkillDetected(eventId, L4D2Skill_SpecialPinClear);
			if (clearResult < Plugin_Handled)
			{
				Announce_Skill(eventId);
			}
		}
	}
	if (IsValidZombieClass(smoker, L4D2ZombieClass_Smoker))
	{
		Detect_ClearPinStateByAttacker(smoker);
		Detect_ResetSmoker(smoker);
	}
	Detect_ClearSmokerVictim(victim);
}

void Detect_ResetSmoker(int smoker)
{
	if (smoker < 1 || smoker > MaxClients)
	{
		return;
	}

	int victim = Detect_GetSmokerVictimFromState(smoker);
	g_DetectSmoker[smoker].Reset();

	if (victim > 0 && victim <= MaxClients && g_DetectPinRegistry.smokerOwnerByVictim[victim] == smoker)
	{
		g_DetectPinRegistry.smokerOwnerByVictim[victim] = 0;
	}
}

void Detect_ClearSmokerVictim(int victim)
{
	if (victim < 1 || victim > MaxClients)
	{
		return;
	}

	int smoker = g_DetectPinRegistry.smokerOwnerByVictim[victim];
	g_DetectPinRegistry.smokerOwnerByVictim[victim] = 0;

	if (smoker > 0 && smoker <= MaxClients && g_DetectSmoker[smoker].victim == victim)
	{
		g_DetectSmoker[smoker].victim = 0;
		g_DetectSmoker[smoker].reached = false;
	}
}

void Detect_SetPinState(int attacker, int victim, int zombieClass, float timeA, float timeB)
{
	if (attacker < 1 || attacker > MaxClients || victim < 1 || victim > MaxClients)
	{
		return;
	}

	Detect_ClearPinStateByAttacker(attacker);
	Detect_ClearPinStateByVictim(victim);

	g_DetectPinRegistry.pinnedVictimByAttacker[attacker] = victim;
	g_DetectPinRegistry.pinnerByVictim[victim] = attacker;
	g_DetectPinRegistry.pinnedClassByAttacker[attacker] = zombieClass;
	g_fDetectSpecialClearTimeA[attacker] = timeA;
	g_fDetectSpecialClearTimeB[attacker] = timeB;

	if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear pin state set. attacker=%d victim=%d class=%d timeA=%.3f timeB=%.3f",
			attacker,
			victim,
			zombieClass,
			timeA,
			timeB);
	}
}

void Detect_ClearPinStateByAttacker(int attacker)
{
	if (attacker < 1 || attacker > MaxClients)
	{
		return;
	}

	int victim = g_DetectPinRegistry.pinnedVictimByAttacker[attacker];
	g_DetectPinRegistry.pinnedVictimByAttacker[attacker] = 0;
	g_DetectPinRegistry.pinnedClassByAttacker[attacker] = 0;
	g_fDetectSpecialClearTimeA[attacker] = -1.0;
	g_fDetectSpecialClearTimeB[attacker] = -1.0;

	if (victim > 0 && victim <= MaxClients && g_DetectPinRegistry.pinnerByVictim[victim] == attacker)
	{
		g_DetectPinRegistry.pinnerByVictim[victim] = 0;
	}

	if (victim > 0 && Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear pin state cleared by attacker. attacker=%d victim=%d",
			attacker,
			victim);
	}
}

void Detect_ClearPinStateByVictim(int victim)
{
	if (victim < 1 || victim > MaxClients)
	{
		return;
	}

	int attacker = g_DetectPinRegistry.pinnerByVictim[victim];
	g_DetectPinRegistry.pinnerByVictim[victim] = 0;

	if (attacker > 0 && attacker <= MaxClients && g_DetectPinRegistry.pinnedVictimByAttacker[attacker] == victim)
	{
		g_DetectPinRegistry.pinnedVictimByAttacker[attacker] = 0;
		g_DetectPinRegistry.pinnedClassByAttacker[attacker] = 0;
		g_fDetectSpecialClearTimeA[attacker] = -1.0;
		g_fDetectSpecialClearTimeB[attacker] = -1.0;
	}

	if (attacker > 0 && Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear pin state cleared by victim. victim=%d attacker=%d",
			victim,
			attacker);
	}
}

bool Detect_IsPinnedClass(int infected)
{
	return infected > 0 && infected <= MaxClients
		&& g_DetectPinRegistry.pinnedVictimByAttacker[infected] > 0
		&& g_DetectPinRegistry.pinnedClassByAttacker[infected] >= view_as<int>(L4D2ZombieClass_Smoker)
		&& g_DetectPinRegistry.pinnedClassByAttacker[infected] <= view_as<int>(L4D2ZombieClass_Charger);
}

bool Detect_IsStillPinning(int infected, int victim)
{
	if (!IsValidInfected(infected) || !IsValidSurvivor(victim))
	{
		if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
		{
			Skills_Debug(PlayerSkillsDebug_Detect,
				"SpecialClear still pinning check. infected=%d victim=%d result=0 reason=invalid",
				infected,
				victim);
		}
		return false;
	}

	if (L4D2_GetSpecialInfectedDominatingMe(victim) == infected)
	{
		if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
		{
			Skills_Debug(PlayerSkillsDebug_Detect,
				"SpecialClear still pinning check. infected=%d victim=%d result=1 reason=dominating",
				infected,
				victim);
		}
		return true;
	}

	int currentVictim = Detect_GetCurrentPinnedVictim(infected);
	if (currentVictim == victim)
	{
		if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
		{
			Skills_Debug(PlayerSkillsDebug_Detect,
				"SpecialClear still pinning check. infected=%d victim=%d result=1 reason=survivor_victim",
				infected,
				victim);
		}
		return true;
	}

	bool queuedPummel = IsValidZombieClass(infected, L4D2ZombieClass_Charger)
		&& L4D2_IsInQueuedPummel(infected)
		&& L4D2_GetQueuedPummelVictim(infected) == victim;

	if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear still pinning check. infected=%d victim=%d result=%d reason=queued_pummel",
			infected,
			victim,
			queuedPummel ? 1 : 0);
	}

	return queuedPummel;
}

bool Detect_IsValidTeamClear(int clearer, int pinner)
{
	if (!IsValidSurvivor(clearer) || !Detect_IsPinnedClass(pinner))
	{
		if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
		{
			Skills_Debug(PlayerSkillsDebug_Detect,
				"SpecialClear valid clear check. clearer=%d pinner=%d result=0 reason=invalid_inputs pinnedClass=%d pinvictim=%d",
				clearer,
				pinner,
				pinner >= 1 && pinner <= MaxClients ? g_DetectPinRegistry.pinnedClassByAttacker[pinner] : 0,
				pinner >= 1 && pinner <= MaxClients ? g_DetectPinRegistry.pinnedVictimByAttacker[pinner] : 0);
		}
		return false;
	}

	int pinvictim = Detect_GetCurrentPinnedVictim(pinner);
	if (!IsValidSurvivor(pinvictim))
	{
		return false;
	}

	if (pinvictim != g_DetectPinRegistry.pinnedVictimByAttacker[pinner])
	{
		Detect_SetPinState(pinner, pinvictim, GetClientZombieClass(pinner), g_fDetectSpecialClearTimeA[pinner], g_fDetectSpecialClearTimeB[pinner]);
	}

	if (!IsValidSurvivor(pinvictim) || clearer == pinvictim)
	{
		if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
		{
			Skills_Debug(PlayerSkillsDebug_Detect,
				"SpecialClear valid clear check. clearer=%d pinner=%d pinvictim=%d result=0 reason=bad_pinvictim",
				clearer,
				pinner,
				pinvictim);
		}
		return false;
	}

	if (!Detect_IsStillPinning(pinner, pinvictim))
	{
		Detect_ClearPinStateByAttacker(pinner);
		if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
		{
			Skills_Debug(PlayerSkillsDebug_Detect,
				"SpecialClear valid clear check. clearer=%d pinner=%d pinvictim=%d result=0 reason=not_still_pinning",
				clearer,
				pinner,
				pinvictim);
		}
		return false;
	}

	if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear valid clear check. clearer=%d pinner=%d pinvictim=%d class=%d timeA=%.3f timeB=%.3f result=1",
			clearer,
			pinner,
			pinvictim,
			g_DetectPinRegistry.pinnedClassByAttacker[pinner],
			g_fDetectSpecialClearTimeA[pinner],
			g_fDetectSpecialClearTimeB[pinner]);
	}

	return true;
}

void Detect_EmitSpecialClear(int clearer, int pinner, bool withShove, bool fromKill = false, bool headshot = false)
{
	if (!Detect_IsPinnedClass(pinner))
	{
		if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
		{
			Skills_Debug(PlayerSkillsDebug_Detect,
				"SpecialClear emit aborted. clearer=%d pinner=%d withShove=%d reason=not_pinned_class",
				clearer,
				pinner,
				withShove ? 1 : 0);
		}
		return;
	}

	int pinvictim = Detect_GetCurrentPinnedVictim(pinner);
	if (!IsValidSurvivor(pinvictim))
	{
		Detect_ClearPinStateByAttacker(pinner);
		return;
	}

	if (pinvictim != g_DetectPinRegistry.pinnedVictimByAttacker[pinner])
	{
		Detect_SetPinState(pinner, pinvictim, GetClientZombieClass(pinner), g_fDetectSpecialClearTimeA[pinner], g_fDetectSpecialClearTimeB[pinner]);
	}

	if (!IsValidSurvivor(clearer) || !IsValidSurvivor(pinvictim))
	{
		if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
		{
			Skills_Debug(PlayerSkillsDebug_Detect,
				"SpecialClear emit aborted. clearer=%d pinner=%d pinvictim=%d withShove=%d reason=invalid_targets",
				clearer,
				pinner,
				pinvictim,
				withShove ? 1 : 0);
		}
		Detect_ClearPinStateByAttacker(pinner);
		return;
	}

	float now = GetGameTime();
	int eventId = Skills_CreateEvent(L4D2Skill_SpecialPinClear);
	int eventIndex = Skills_GetEventIndex(eventId);
	if (eventIndex == -1)
	{
		if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
		{
			Skills_Debug(PlayerSkillsDebug_Detect,
				"SpecialClear emit aborted. clearer=%d pinner=%d pinvictim=%d withShove=%d reason=no_event_slot",
				clearer,
				pinner,
				pinvictim,
				withShove ? 1 : 0);
		}
		Detect_ClearPinStateByAttacker(pinner);
		return;
	}

	g_SkillEvents[eventIndex].actor.Capture(clearer);
	g_SkillEvents[eventIndex].victim.Capture(pinner);
	g_SkillEvents[eventIndex].zombieClass = g_DetectPinRegistry.pinnedClassByAttacker[pinner];
	g_SkillEvents[eventIndex].timeA = g_fDetectSpecialClearTimeA[pinner] >= 0.0 ? (now - g_fDetectSpecialClearTimeA[pinner]) : -1.0;
	g_SkillEvents[eventIndex].timeB = g_fDetectSpecialClearTimeB[pinner] >= 0.0 ? (now - g_fDetectSpecialClearTimeB[pinner]) : -1.0;
	g_SkillEvents[eventIndex].withShove = withShove;
	g_SkillEvents[eventIndex].pinVictim.Capture(pinvictim);
	if (fromKill)
	{
		int normalizedDamage = 0;
		int normalizedShots = 0;
		int normalizedWeaponId = L4D2WeaponId_None;

		g_SkillEvents[eventIndex].damageScope = L4D2SkillDamageScope_SkillWindow;
		if (Detect_GetNormalizedSiLifeContributionByAttacker(
			pinner,
			view_as<L4D2ZombieClassType>(g_SkillEvents[eventIndex].zombieClass),
			clearer,
			normalizedDamage,
			normalizedShots,
			normalizedWeaponId))
		{
			g_SkillEvents[eventIndex].damage = normalizedDamage;
			g_SkillEvents[eventIndex].actorDamage = normalizedDamage;
			g_SkillEvents[eventIndex].shots = normalizedShots;
			g_SkillEvents[eventIndex].actorWeaponId = normalizedWeaponId;
		}
		else
		{
			g_SkillEvents[eventIndex].damage = Detect_GetSiLifeDamageByAttacker(pinner, clearer);
			g_SkillEvents[eventIndex].actorDamage = g_SkillEvents[eventIndex].damage;
			g_SkillEvents[eventIndex].shots = Detect_GetSiLifeShotsByAttacker(pinner, clearer);
			g_SkillEvents[eventIndex].actorWeaponId = Detect_GetSiLifeWeaponIdByAttacker(pinner, clearer);
		}
		g_SkillEvents[eventIndex].headshot = Detect_ResolveHeadshot(pinner, clearer, headshot);
	}

	if (Skills_IsDebugEnabled(PlayerSkillsDebug_Detect))
	{
		Skills_Debug(PlayerSkillsDebug_Detect,
			"SpecialClear emit payload. clearer=%d pinner=%d class=%d pinvictim=%d withShove=%d headshot=%d timeA=%.3f timeB=%.3f",
			clearer,
			pinner,
			g_DetectPinRegistry.pinnedClassByAttacker[pinner],
			pinvictim,
			withShove ? 1 : 0,
			g_SkillEvents[eventIndex].headshot ? 1 : 0,
			g_SkillEvents[eventIndex].timeA,
			g_SkillEvents[eventIndex].timeB);
	}

	Action result = API_FireSkillDetected(eventId, L4D2Skill_SpecialPinClear);
	if (result < Plugin_Handled)
	{
		Announce_Skill(eventId);
	}

	Detect_ClearPinStateByAttacker(pinner);
}
