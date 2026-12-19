// Kestrel X2 KFCS 0.8.18
wait until ship:unpacked.
print "KFCS 0.8.18 - esperando enlace con KSC".
wait until homeconnection:isconnected.
runpath("0:/kfcs.ks").
