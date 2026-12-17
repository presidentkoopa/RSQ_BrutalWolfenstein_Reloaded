// Melee: knife, axe, Spear of Destiny. Swing the controller: a fast enough swing hits with
// Brutal Wolfenstein's own attack actor at the blade, along the swing. The trigger thrusts
// (the same attack straight ahead), as BWolf's fire button does.

class RSQBW_Melee : RSQBW_Gun abstract
{
	Name rHit;			// BWolf attack actor
	Vector3 rBlade;		// blade point, gun frame
	double rSwing;		// metres per second to count as a swing
	Sound sSwing;
	bool rJab;			// a fist: forward jabs only (swing.zs)
	RSQBW_Swing swing;
	// work list #13, the second trigger as Brutal Wolfenstein's own AltFire (ALT_MELEE): rAltHit straight ahead from the blade,
	// rAltCount of them fanned rAltFan degrees apart; with berserk rAltHitBerserk, twice each
	Name rAltHit, rAltHitBerserk;
	int rAltCount;
	double rAltFan;
	Sound sAlt;

	void AltStrike(PlayerPawn pm)
	{
		bool strong = pm.FindInventory('PowerStrength', true) != null;
		class<Actor> hit = RSQBW_Util.ClsActor(strong && rAltHitBerserk != 'None' ? rAltHitBerserk : rAltHit);
		if (!hit) return;
		Vector3 tip = gp.ToWorld(rBlade) - gp.f * 8;
		double ang = atan2(gp.f.y, gp.f.x), pit = -atan2(gp.f.z, gp.f.xy.Length());
		int n = max(1, rAltCount);
		for (int i = 0; i < n; i++)
		{
			double a = ang + (i - (n - 1) / 2.0) * rAltFan;
			for (int k = 0; k < (strong ? 2 : 1); k++)
			{
				let b = Spawn(hit, tip, ALLOW_REPLACE);
				if (!b) continue;
				b.target = pm; b.angle = a; b.pitch = pit;
				b.Vel3DFromAngle(max(b.Speed, 20), a, pit);
			}
		}
		if (sAlt) pm.A_StartSound(sAlt, CHAN_WEAPON);
	}

	// the trigger: a thrust (the same attack straight ahead). The Spear overrides it with its parent's projectile stream.
	virtual void TriggerShot(PlayerPawn pm)
	{
		Vector3 tip = gp.ToWorld(rBlade);
		Strike(pm, tip - gp.f * 8, gp.f);	// from just behind the tip, straight ahead
	}

	override void DoEffect()
	{
		let pm = PlayerPawn(Owner);
		if (!pm || !pm.player || pm.player.ReadyWeapon != self || !rigReady) { Super.DoEffect(); return; }
		Super.DoEffect();
		Vector3 blade = gp.ToWorld(rBlade);
		if (!swing) swing = new('RSQBW_Swing');
		if (swing.Tick(pm, blade, rSwing, rJab)) Strike(pm, blade, swing.dir);
	}

	void Strike(PlayerPawn pm, Vector3 blade, Vector3 dir)
	{
		class<Actor> hit = RSQBW_Util.ClsActor(rHit);
		if (!hit) return;
		double ang = atan2(dir.y, dir.x);
		double pit = -atan2(dir.z, dir.xy.Length());
		let a = Spawn(hit, blade, ALLOW_REPLACE);
		if (!a) return;
		a.target = pm;
		a.angle = ang;
		a.pitch = pit;
		a.Vel3DFromAngle(max(a.Speed, 20), ang, pit);
		pm.A_StartSound(sSwing, CHAN_WEAPON);
	}

	States
	{
	Shoot:
		#### # 1
		{
			let w = RSQBW_Melee(invoker);
			let pm = PlayerPawn(self);
			if (w && pm) w.TriggerShot(pm);
			return A_RSQBWWait();
		}
		Goto ReadyLoop;
	}
}

class RSQBW_Knife : RSQBW_Melee
{
	Default { Weapon.SlotNumber 1; Weapon.SelectionOrder 3000; Tag "Knife"; }
	override void SetupRig()
	{
		RigAmmo('BWKnifeAndMelee', 'None', 'None', 'RQKN', 0);
		rFeed = F_DIRECT; rAuto = true; rTics = 10;
		rHit = 'KnifeAttack'; rBlade = (0.2, 0, 0); rSwing = 2.2; sSwing = "Knife/Swing"; sDraw = "AxePickUp";
		rKick = 0;
		// the second trigger: Brutal Wolfenstein's knife AltFire, a punch (MeleeStrike2; berserk: MeleeStrike1Smash twice)
		rAlt = ALT_MELEE; rAltHit = 'MeleeStrike2'; rAltHitBerserk = 'MeleeStrike1Smash'; rAltCount = 1; rAltFan = 0; sAlt = "fstatk";
	}
	override bool CanShoot() { return true; }
}

class RSQBW_Axe : RSQBW_Melee
{
	Default { Inventory.PickupSound "AXEDRAW"; Weapon.SlotNumber 1; Weapon.SelectionOrder 3100; Tag "Axe"; }
	override void SetupRig()
	{
		RigAmmo('BWAxe2', 'None', 'None', 'RQAX', 0);
		rFeed = F_DIRECT; rAuto = true; rTics = 14;
		rHit = 'AxeAttack'; rBlade = (0.30, 0, 0.11); rSwing = 2.5; sSwing = "weapons/gswing"; sDraw = "AXEDRAW";
		rKick = 0;
		// the second trigger: Brutal Wolfenstein's axe AltFire, a wide sweep (AltAxeAttack at 0 and 20 degrees each way;
		// berserk: twice each)
		rAlt = ALT_MELEE; rAltHit = 'AltAxeAttack'; rAltHitBerserk = 'AltAxeAttack'; rAltCount = 3; rAltFan = 20; sAlt = "weapons/gswing";
	}
	override bool CanShoot() { return true; }
}

class RSQBW_Spear : RSQBW_Melee
{
	Default { Inventory.PickupSound "p_spear"; Weapon.SlotNumber 1; Weapon.SelectionOrder 3200; Tag "Spear of Destiny"; }
	override void SetupRig()
	{
		RigAmmo('BWSOD', 'SpearAmmo', 'None', 'RQSD', 0);
		rFeed = F_DIRECT; rAuto = true; rTics = 12;
		rHit = 'SoDMelee'; rBlade = (1.1, 0, 0); rSwing = 2.0; sSwing = "weapons/gswing"; sDraw = "SPEARUP";
		rKick = 0;
	}
	override bool CanShoot() { return true; }

	// work list #13: the trigger is Brutal Wolfenstein's Spear Fire (SOD.dec): while held, SpearProjectile from the tip, a
	// spear round each (the parent takes two for each pair), the UNMLOP loop playing; after six a 30-tic cool-down (its
	// SpearCooldown), UNMSTO when it stops. With no spear rounds the trigger thrusts, as before. The swing is its AltFire.
	int combo;
	bool looping;
	override void TriggerShot(PlayerPawn pm)
	{
		class<Actor> pr = RSQBW_Util.ClsActor('SpearProjectile');
		class<Inventory> ac = RSQBW_Util.ClsInventory('SpearAmmo');
		let am = ac ? pm.FindInventory(ac) : null;
		if (!pr || !am || am.Amount < 1)
		{
			StopLoop(pm, false);
			rTics = 12;
			Super.TriggerShot(pm);
			return;
		}
		if (!(sv_infiniteammo || pm.FindInventory('PowerInfiniteAmmo', true))) am.Amount--;
		Vector3 tip = gp.ToWorld(rBlade);
		double ang = atan2(gp.f.y, gp.f.x) + frandom(-1, 1), pit = -atan2(gp.f.z, gp.f.xy.Length()) + frandom(-1, 1);
		let b = Spawn(pr, tip, ALLOW_REPLACE);
		if (b)
		{
			b.target = pm; b.angle = ang; b.pitch = pit;
			b.Vel3DFromAngle(b.Speed, ang, pit);
		}
		pm.A_AlertMonsters();
		if (!looping) { pm.A_StartSound("UNMLOP", CHAN_7, CHANF_LOOPING); looping = true; }
		rTics = 2;
		if (++combo >= 6) { StopLoop(pm, true); rTics = 30; }
	}
	void StopLoop(PlayerPawn pm, bool stop)
	{
		combo = 0;
		if (!looping) return;
		looping = false;
		pm.A_StopSound(CHAN_7);
		pm.A_StartSound("UNMSTO", CHAN_AUTO);
	}
	override void DoEffect()
	{
		Super.DoEffect();
		let pm = PlayerPawn(Owner);
		if (looping && pm && pm.player && !(pm.player.cmd.buttons & (bOffhandWeapon ? BT_OFFHANDATTACK : BT_ATTACK))) StopLoop(pm, true);
	}
}

// Bare hands: the gun hand as a fist (BD22 VR Weapons' hand mesh). Swing it to punch with Brutal Wolfenstein's own punch
// (MeleeStrike2). Handed to every VR player by the handler; slot 1.
class RSQBW_Fists : RSQBW_Melee
{
	Default { Weapon.SlotNumber 1; Weapon.SelectionOrder 3700; Tag "Fists"; +WEAPON.CHEATNOTWEAPON +INVENTORY.UNDROPPABLE +INVENTORY.UNTOSSABLE }
	override void SetupRig()
	{
		RigAmmo('None', 'None', 'None', 'RQFS', 0);
		rFeed = F_DIRECT; rAuto = true; rTics = 12;
		rHit = 'MeleeStrike2'; rBlade = (0.02, 0.014, -0.043); rSwing = 2.5; rJab = true; sSwing = "fstatk"; rNoTrigger = true;	// the knuckles; 2.5 m/s as BD22 VR
		rKick = 0;
	}
	// swing to punch: the trigger throws no canned punch (BD22 VR's "No Trigger Punch") and makes no sound (rNoTrigger)
	override bool CanShoot() { return false; }
}
