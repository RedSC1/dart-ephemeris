# Built-in ephemeris coefficient provenance

This note identifies the inputs and generated files used by Taiyin's built-in
planetary and lunar models. Full upstream coefficient packages and the DE441
BSP used for fitting are not included. Prebuilt OPM2 products are separate and
carry their own source metadata. See the accompanying `NOTICE` for attribution.

## ELP/MPP02 lunar model

The frequency basis comes from the DE405-constant variant (`icor=1`) of
ELP/MPP02. The ELP theory was developed by Michelle Chapront-Touzé and Jean
Chapront; the [ELP/MPP02 revision](https://www.aanda.org/articles/aa/pdf/2003/23/aa3101.pdf)
by Jean Chapront and Gérard Francou incorporates P. Bidart's MPP01 planetary
perturbations (DOI: `10.1051/0004-6361:20030529`).

- Publisher: SYRTE, Paris Observatory. The six inputs were `ELP_MAIN.S1`,
  `ELP_MAIN.S2`, `ELP_MAIN.S3`, `ELP_PERT.S1`, `ELP_PERT.S2`, and `ELP_PERT.S3`.
  They were originally published in the directory
  `ftp://cyrano-se.obspm.fr/pub/2_lunar_solutions/2_elpmpp02/`.
- The older compact fit used a 35,901-term intermediate conversion
  (`elpmpp02_data.js`, revision `6453eaa83a28537528acdf9e2ec4e98db94784ef`,
  SHA-256 `e1fe9e6f9487d05a7dd70eb01edf74d59334147aa253a62d9ec1f2676a12248d`).
  It retained 1,175 phase terms before fitting a sparse DE441 residual. Its fit
  artifact SHA-256 is `9cf1c94126c3a3d031546cd68da3474f99ba74a33d95661875252b4c16ce10ea`,
  recorded in `src/legacy/compact_lunar_elp_coefficients.inc`.
- The current long-range model, in `src/internal/long_range_lunar_elp_coefficients.inc`,
  uses the ELP/MPP02-derived basis with 1,241 folded terms and 763 shared phase
  arguments. It was imported from the same frozen composite payload as the
  planetary model below. The older fit's checksum does not identify this table.

## VSOP2013 and TOP2013 planetary models

- Mercury, Venus, physical Earth, and Mars use offline conversions of the
  [VSOP2013 elliptic-element solutions](https://ftp.imcce.fr/pub/ephem/planets/vsop2013/solution/)
  (`VSOP2013p1.dat` through `VSOP2013p4.dat`). The third solution describes
  the Earth–Moon barycenter; the Earth table incorporates the lunar offset
  during generation and returns the physical geocenter.
- Jupiter, Saturn, Uranus, and Neptune use selected terms from the
  [TOP2013 L/B/R tables](https://ftp.imcce.fr/pub/ephem/planets/top2013/)
  (`TOP2013LBR.dat`).
- The conversion expresses the series in a common harmonic basis, folds in
  fitted DE441 residual terms, and records the transformation from the
  source frame to the mean J2000 ecliptic frame. The generated C++ table
  contains 8,697 planetary terms in 209 groups.

| IMCCE source file | Last modified (official FTP listing) | SHA-256 |
| --- | --- | --- |
| `VSOP2013p1.dat` | 2013-06-12 | `5f23200176fbf5375f0601743cc1fcc743c3dbec86364a6615b1c98a5ba66a2f` |
| `VSOP2013p2.dat` | 2013-06-12 | `1c79c368f8ba68ed5bf98468bb7c4188421fee8a8555e0d42aa313daae8e22f6` |
| `VSOP2013p3.dat` | 2013-06-12 | `5f620e683e620e011ea3468ecadea0332094e0c22e208c06860bc2e16ddc4a76` |
| `VSOP2013p4.dat` | 2013-06-12 | `6ff5680e11a24740ae452a0c9d9dbcd047af5d3653a4f1289209c52fc4767e1e` |
| `TOP2013LBR.dat` | 2013-06-12 | `1cff6f0eedbe7d1907d3f8a13c2fe0254ebe2cd72d5519fa625457c12151dea0` |

The checked-in C++ artifact records the source revision
`98cb7a07db154dd779815699af7b8ee4dca8674a` and the normalized composite
payload SHA-256 `b316fc96f64835c4002b5888c5058b8f2d5e66ee8001103fd8bdd6a6f1f9fc39`.
That digest identifies the intermediate payload, including the imported
lunar model, not the original distributions or the emitted C++ file.

## Upstream terms

### VSOP2013 and TOP2013

The Space Service of the Paris Observatory (SE-OP) lists both theories in
its [product catalogue](https://seop.obspm.fr/en/products/). The five inputs
above are the coefficient files currently available from the official IMCCE
data directories. For those files, Taiyin follows the [SE-OP data terms](https://seop.obspm.fr/en/terms/),
which apply [Licence Ouverte 2.0](https://www.data.gouv.fr/pages/legal/licences/etalab-2-0)
to data the service produces and makes available. The licence permits
adaptation, redistribution, and commercial reuse with attribution to the
source and the last data update. See the official directory links and dates
above and the attribution in `NOTICE`.

Taiyin distributes a transformed, DE441-calibrated series rather than the
original coefficient files. Apache-2.0 applies to Taiyin's own
implementation and contributions, not as a replacement for the source
data licence. This attribution is for the coefficient data, not for the
Fortran code or documentation in the separate
[VSOP/TOP construction archive](https://ftp.imcce.fr/pub/ephem/theory/construction_VSOP%2BTOP/),
whose README refers to the [IMCCE legal notice](https://www.imcce.fr/mentions-legales).

### ELP/MPP02 — pending confirmation

The historical SYRTE release material identifies the authors and publications
but does not state explicit redistribution terms. We have not confirmed that
the current SE-OP data policy covers this release or Taiyin's fitted lunar
table. The lunar fit recalibrates phases and adds DE441 residual terms, but
it is not a refit of every upstream amplitude.

Both derived tables retain the upstream attribution and any applicable
copyrights. They are kept separate from the planetary tables and evaluation
code pending a replacement lunar series. Apache-2.0 covers Taiyin's own
implementation and original contributions; it does not grant rights to the
underlying coefficients. This issue is specific to the ELP/MPP02-based
fallback and does not apply to the separately generated JPL OPM2 Moon file.

See `LICENSE` at the repository root or alongside this file in the installed
package. Taiyin's code license does not assign a license to upstream data.
