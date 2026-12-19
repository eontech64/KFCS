// KFCS 0.5.2. Flight-only PAW names for the two tagged X2 VTOL modules.
// This adapter never writes an engine command, limiter or action group.
using UnityEngine;
namespace Kestrel {
    [KSPAddon(KSPAddon.Startup.Flight, false)]
    public sealed class KfcsAuxFields : MonoBehaviour {
        private float nextScan;
        public void Update() {
            if (Time.unscaledTime < nextScan) return;
            nextScan = Time.unscaledTime + 0.5f;
            Vessel v = FlightGlobals.ActiveVessel;
            if (v == null || v.packed || v.parts == null) return;
            foreach (Part p in v.parts) {
                if (p == null || p.Modules == null) continue;
                bool fan = p.name == "M2X.FuselageLiftFan";
                if (!fan && p.name != "M2X.HeavyVTOL") continue;
                var tag = p.FindModuleImplementing<kOS.Module.KOSNameTag>();
                if (tag == null || tag.nameTag != (fan ? "KFCS_FAN_052" : "KFCS_EDGAR_052")) continue;
                var engine = p.FindModuleImplementing<ModuleEnginesFX>();
                if (engine == null) continue;
                var pct = engine.Fields["independentThrottlePercentage"];
                var mode = engine.Fields["independentThrottle"];
                if (pct == null || mode == null) continue;
                var slider = pct.uiControlFlight as UI_FloatRange;
                if (slider == null) continue;
                // kOS quantizes SETFIELD to the PAW increment (normally 1%).
                if (slider.stepIncrement != 0.01f) slider.stepIncrement = 0.01f;
                if (mode.guiName != "KFCS Mode") mode.guiName = "KFCS Mode";
                if (pct.guiName != "KFCS AUX") pct.guiName = "KFCS AUX";
            }
        }
    }
}
