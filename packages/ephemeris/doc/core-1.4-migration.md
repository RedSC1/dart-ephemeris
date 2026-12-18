# Taiyin 1.4.0 integration

Build all three native modules from the same C++ 1.4.0 checkout. The workflow
pins the immutable public commit `85bd24c3b15c29be917f56950ee965195c27089a`;
the release tag is not required for development validation.

```dart
context.time.setDeltaTModel(
  DeltaTModel.estimatedDe441, family: EphemerisFamily.de441);
context.time.setLunarTidalAccelerationModel(LunarTidalAccelerationModel.de441);
final houses = context.astrology.siderealHousesAtTt(
  tt, system: HouseSystem.meridian,
  referencePlane: SiderealReferencePlane.meanEclipticJ2000,
);
```

Tidal acceleration can also be set explicitly in arcseconds per century
squared, or registered under a custom ID >= 1000. It does not change the
ephemeris route. Local solar and lunar eclipse visibility options now include
`preciseVisibility` to request a full horizon search.
