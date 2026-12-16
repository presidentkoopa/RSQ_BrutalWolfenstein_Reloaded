// Swaps Brutal Wolfenstein's 2D guns for the VR ones. BWolf is DECORATE, so ZScript can't
// inherit from it or 'replaces' it at compile time: everything is by name, at run time.

class RSQBW_Handler : EventHandler
{
	static const string kFrom[] = {
		"MP40", "Colt1911", "WaltherP38", "LugerP08", "BWRevolver", "BWThompson", "BWPapasha", "BWSTG44", "BWFG42", "BWBAR", "BWTGUN", "BWAuto5", "BWM30", "BWAA12", "BWG43", "BWGarand", "BWKar98", "BWKar98Classic", "BWMG42", "BWGatling", "BWPANZERFAUST", "Panzerschreck", "BWFM", "BWTesla", "BWKnifeAndMelee", "BWAxe2", "BWSOD", "Dual1911", "DualP38", "DualP08", "DualRevolver", "DualTommy", "DualPPSH", "DualBAR", "DualMP40", "DualFG42", "DualSTG44", "DualAuto5", "DualM30", "DUALAA12", "DualGarand", "DualG43", "DualMG42", "DualGatling", "DualTesla", "GoldenP08", "BLUEMP40", "NebelWerfer", "Leichenfaust", "Leichenfaust_1943"};
	static const string kTo[] = {
		"RSQBW_MP40", "RSQBW_Colt1911", "RSQBW_WaltherP38", "RSQBW_LugerP08", "RSQBW_Revolver", "RSQBW_Thompson", "RSQBW_PPSh41", "RSQBW_StG44", "RSQBW_FG42", "RSQBW_BAR", "RSQBW_TrenchGun", "RSQBW_Auto5", "RSQBW_M30", "RSQBW_AA12", "RSQBW_G43", "RSQBW_Garand", "RSQBW_Kar98k", "RSQBW_Kar98k", "RSQBW_MG42", "RSQBW_Gatling", "RSQBW_Panzerfaust", "RSQBW_Panzerschreck", "RSQBW_Flammenwerfer", "RSQBW_Tesla", "RSQBW_Knife", "RSQBW_Axe", "RSQBW_Spear", "RSQBW_Colt1911", "RSQBW_WaltherP38", "RSQBW_LugerP08", "RSQBW_Revolver", "RSQBW_Thompson", "RSQBW_PPSh41", "RSQBW_BAR", "RSQBW_MP40", "RSQBW_FG42", "RSQBW_StG44", "RSQBW_Auto5", "RSQBW_M30", "RSQBW_AA12", "RSQBW_Garand", "RSQBW_G43", "RSQBW_MG42", "RSQBW_Gatling", "RSQBW_Tesla", "RSQBW_GoldenP08", "RSQBW_BlueMP40", "RSQBW_Nebelwerfer", "RSQBW_Leichenfaust", "RSQBW_Leichenfaust1943"};

	// Brutal Wolfenstein's "you carry two of these" tokens (WeaponSpawner.dec DualPickup) and the gun each one pairs
	static const string kDualTok[] = {
		"HasDual1911", "HasDualP38", "HasDualP08", "HasDualRevolver", "HasDualMP40", "HasDualThompson", "HasDualPPSH", "HasDualSTG44", "HasDualFG42", "HasDualBAR", "HasDualG43", "HasDualGarand", "HasDualAuto5", "HasDualAA12", "HasDualM30", "HasDualMG42", "HasDualGatling", "HasDualTesla"};
	static const string kDualGun[] = {
		"RSQBW_Colt1911", "RSQBW_WaltherP38", "RSQBW_LugerP08", "RSQBW_Revolver", "RSQBW_MP40", "RSQBW_Thompson", "RSQBW_PPSh41", "RSQBW_StG44", "RSQBW_FG42", "RSQBW_BAR", "RSQBW_G43", "RSQBW_Garand", "RSQBW_Auto5", "RSQBW_AA12", "RSQBW_M30", "RSQBW_MG42", "RSQBW_Gatling", "RSQBW_Tesla"};

	// RSQ Grenade is loaded (found by its handler's name, a String looked up at run time: no dependency). Its quick grenade is
	// the only one then (owner 2026-12-16), so +user1 throws nothing of this pack's.
	static bool RSQGrenade()
	{
		String n = "RSQGN_Handler";
		class<Object> c = n;
		return c != null;
	}

	// Brutal Wolfenstein's own quick move (its CustomInventory, a start item of its player): used as its key uses it
	static void UseMove(PlayerPawn mo, Name item)
	{
		class<Inventory> c = RSQBW_Util.ClsInventory(item);
		let it = c ? mo.FindInventory(c) : null;
		if (it) mo.UseInventory(it);
	}

	// THE SERIES' BUTTONS (RSQ Controls, rsq_ubqseries design/controls/CONTROLS.md), read from the synced command:
	//   stick down, +zoom:            kick. Brutal Wolfenstein's own kick (BWKick), which its guns start from their Zoom state.
	//   grip + A, +user3:             Dual, as the Dual Wield key.
	//   grip + stick up, +user1:      quick grenade. Brutal Wolfenstein's own toss (BWGrenadeX); nothing with RSQ Grenade loaded.
	//   grip + stick down, +reload:   the gun hand's gun reloads from its Reload state; the off hand's gun is reloaded here (the
	//                                 engine sends the off hand's Reload only on +oh_reload, which the layout does not bind).
	void Buttons(PlayerInfo p)
	{
		let mo = p.mo;
		if (mo.health <= 0) return;
		int now = p.cmd.buttons, was = p.oldbuttons;
		let g = RSQBW_Gun(p.ReadyWeapon);
		if ((now & BT_ZOOM) && !(was & BT_ZOOM) && g) UseMove(mo, 'BWKick');
		if ((now & BT_USER3) && !(was & BT_USER3)) RSQBW_Dual.Toggle(p);
		if ((now & BT_USER1) && !(was & BT_USER1) && g && !RSQGrenade()) UseMove(mo, 'BWGrenadeX');
		if ((now & BT_RELOAD) && !(was & BT_RELOAD))
		{
			let o = RSQBW_Gun(p.OffhandWeapon);
			if (o && o.rigReady) o.QuickReload(mo);
		}
	}

	override void CheckReplacement(ReplaceEvent e)
	{
		if (!e.Replacee) return;
		let on = CVar.FindCVar("sv_rsqbw_replace");
		if (on && !on.GetBool()) return;
		Name n = e.Replacee.GetClassName();
		// Doom's Fist stands for "the bare hand" to the RSQ series (the Wheel's fist card asks what replaces it): ours
		if (n == 'Fist') { e.Replacement = 'RSQBW_Fists'; return; }
		for (int i = 0; i < kFrom.Size(); i++)
		{
			if (n == Name(kFrom[i]))
			{
				class<Actor> to = kTo[i];
				if (to) e.Replacement = to;
				return;
			}
		}
	}

	// guns that arrive some other way (start items, give, scripts) are swapped in the inventory
	override void WorldTick()
	{
		// the off hand, every tic (BD22 VR's Upkeep)
		for (int p = 0; p < MAXPLAYERS; p++)
			if (playeringame[p] && players[p].mo) { RSQ_Hands.Upkeep(players[p].mo); Buttons(players[p]); }
		if (level.maptime % 5) return;
		for (int p = 0; p < MAXPLAYERS; p++)
		{
			if (!playeringame[p] || !players[p].mo) continue;
			let pm = players[p].mo;
			for (int i = 0; i < kFrom.Size(); i++)
			{
				class<Inventory> from = RSQBW_Util.ClsInventory(kFrom[i]);
				class<Inventory> to = RSQBW_Util.ClsInventory(kTo[i]);
				if (!from || !to) continue;
				let old = Weapon(pm.FindInventory(from, false));
				if (!old || old.GetClass() != from) continue;
				let neu = Weapon(pm.FindInventory(to));
				if (!neu)
				{
					pm.GiveInventory(to, 1);
					neu = Weapon(pm.FindInventory(to));
				}
				// THE SECOND GUN. Brutal Wolfenstein's pickups (its *Spawner items) test for its own gun class, which is never
				// carried here, so a second pickup hands over that class again: it lands here with the VR gun already owned.
				else RSQBW_Dual.Second(pm, RSQBW_Gun(neu));
				// Brutal Wolfenstein's "Dual" guns are its pair of that gun: ours is the gun with its second one (dual.zs)
				String fn = kFrom[i];
				if (fn.Left(4) ~== "Dual") { let g = RSQBW_Gun(neu); if (g) g.second = true; }
				bool sel = players[p].ReadyWeapon == old || players[p].PendingWeapon == old;
				if (sel && neu) players[p].PendingWeapon = neu;
				old.Destroy();
			}
			// and its own tokens for a pair, however they were given
			for (int i = 0; i < kDualTok.Size(); i++)
			{
				class<Inventory> tok = RSQBW_Util.ClsInventory(kDualTok[i]);
				if (!tok || !pm.FindInventory(tok)) continue;
				class<Inventory> gc = RSQBW_Util.ClsInventory(kDualGun[i]);
				let g = gc ? RSQBW_Gun(pm.FindInventory(gc)) : null;
				if (g && !g.second) RSQBW_Dual.Second(pm, g);
			}
		}
	}
}
