using System;
using System.Reflection;
using kOS.Safe.Encapsulation;
using kOS.Safe.Encapsulation.Suffixes;
using kOS.Control;
using kOS.Module;
[assembly: KSPAssembly("KFCSPitch", 0, 7)]
[assembly: KSPAssemblyDependency("kOS", 1, 6)]
[assembly: KSPAssemblyDependency("kOS.Safe", 0, 0)]
namespace Kestrel {
    // Diagnostic only. No callbacks or control writes. -9 means no valid sample.
    [kOS.AddOns.kOSAddon("KFCSPITCH")]
    [kOS.Safe.Utilities.KOSNomenclature("KFCSPitchAddon")]
    public sealed class PitchMonitor : kOS.Suffixed.Addon {
        private readonly kOS.SharedObjects context;
        // The installed SteeringManager writes this clamped value to FlightCtrlState.pitch.
        private static readonly FieldInfo Output = typeof(SteeringManager).GetField(
            "accPitch", BindingFlags.NonPublic | BindingFlags.Instance);
        public PitchMonitor(kOS.SharedObjects source) : base(source) {
            context = source;
            AddSuffix("COMMAND", new Suffix<ScalarValue>(() => Read(true)));
            AddSuffix("APPLIED", new Suffix<ScalarValue>(() => Read(false)));
        }
        public override BooleanValue Available() {
            return Output != null && Output.FieldType == typeof(double);
        }
        private ScalarValue Read(bool command) {
            try {
                var vessel = context.Vessel;
                if (vessel == null) return -9;
                double value;
                if (command) {
                    var module = kOSVesselModule.GetInstance(vessel);
                    if (module == null || Output == null || !module.HasFlightControlParameter("steering")) return -9;
                    var steering = module.GetFlightControlParameter("steering") as SteeringManager;
                    if (steering == null || !steering.Enabled) return -9;
                    value = (double)Output.GetValue(steering);
                } else {
                    if (vessel.ctrlState == null) return -9;
                    value = vessel.ctrlState.pitch;
                }
                if (Math.Abs(value) <= 1.001) return value;
            } catch (Exception) { /* unavailable during vessel teardown or API mismatch */ }
            return -9;
        }
    }
}
