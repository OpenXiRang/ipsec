<div align="center">

<h1>ipsec</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-4C6A92?style=flat-square"></a>
<img alt="layer" src="https://img.shields.io/badge/layer-L4-2E3440?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>Cipher · Attest · Zeroize — Symmetric/PQC crypto, entropy, keymgr, and TPM. (10 packages).</sub>

</div>

<hr>

<h3>Packages</h3>

<div align="center">
<table>
<tr><th align="center" valign="middle"><small><small>Package</small></small></th><th align="center" valign="middle"><small><small>Maturity</small></small></th><th align="center" valign="middle"><small><small>Summary</small></small></th></tr>
<tr><td align="center" valign="middle"><small><small><code>alerthdl</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>OpenTitan alert_handler-inspired regwen-locked alert classifier and sticky fatal escalator in BSV and BH.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>crypto</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Hardware cryptographic accelerator supporting AES-128 (ECB encrypt/decrypt), SM4 (GB/T 32907-2016), SHA-256 (FIPS 180-4) and single-cycle hardware key zeroization.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>dcls</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>ISO 26262 ASIL-D dual-core lockstep checker with k=2 cycle staggered delay lines and sticky non-maskable fault latch.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>keymgr</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Monotone key lifecycle manager with DICE/key derivation slots and irreversible disable/zeroize sideload protection.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>lcctrl</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>OpenTitan lc_ctrl-inspired monotonic lifecycle FSM and terminal SCRAP lockdown IP in BSV and BH.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>otbn</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>256-bit multi-limb cryptographic ALU, fault lock, and secure-wipe engine in BSV and BH.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>pqc</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Modular polynomial NTT/INTT and pointwise butterfly engine for ML-KEM and ML-DSA post-quantum cryptography.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>puf</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>PUF enrollment and helper-data reconstruction engine with irreversible read-lock and tamper zeroization.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>rng</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Health-tested bits from an external noise source, debiased into 32-bit words with optional output FIFO.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>tpm</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>QEMU tpm-tis compatible TPM 2.0 locality, status, FIFO, RNG, and PCR engine.</small></small></td></tr>
</table>
</div>

<h3>Verify</h3>

```console
$ ran lint <package>
$ ran test <package>
```

<hr>

<h3>License</h3>

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
