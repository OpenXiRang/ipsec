<div align="center">

<h1>crypto</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v0.3-2E3440?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-BSV-4C6A92?style=flat-square">
<img alt="bus" src="https://img.shields.io/badge/bus-flat-5E81AC?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>Hardware cryptographic accelerator supporting AES-128 (ECB encrypt/decrypt), SM4 (GB/T 32907-2016), SHA-256 (FIPS 180-4) and single-cycle hardware key zeroization.</sub>

</div>

<hr>

<h3>Configuration</h3>

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Knob</small></th><th align="center" valign="middle"><small>Default</small></th><th align="center" valign="middle"><small>Type / Domain</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>aes</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle aes</small></td></tr>
<tr><td align="center" valign="middle"><small><code>sha256</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle sha256</small></td></tr>
<tr><td align="center" valign="middle"><small><code>sm4</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle sm4</small></td></tr>
</table>
</div>

<details>
<summary><sub>Register Map</sub></summary>

<br />

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Offset</small></th><th align="center" valign="middle"><small>Register</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>0x000</code></small></td><td align="center" valign="middle"><small><code>ctrl</code></small></td><td align="center" valign="middle"><small>start, IRQ enable, algorithm select, decrypt, SHA init and single-cycle zeroize</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x004</code></small></td><td align="center" valign="middle"><small><code>sts</code></small></td><td align="center" valign="middle"><small>engine busy, W1C done interrupt and zeroized indicator</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x008</code></small></td><td align="center" valign="middle"><small><code>irq_set</code></small></td><td align="center" valign="middle"><small>write 1 to inject software interrupt</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x010</code></small></td><td align="center" valign="middle"><small><code>key0</code></small></td><td align="center" valign="middle"><small>write-only key word 0 (MSB)</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x014</code></small></td><td align="center" valign="middle"><small><code>key1</code></small></td><td align="center" valign="middle"><small>write-only key word 1</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x018</code></small></td><td align="center" valign="middle"><small><code>key2</code></small></td><td align="center" valign="middle"><small>write-only key word 2</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x01C</code></small></td><td align="center" valign="middle"><small><code>key3</code></small></td><td align="center" valign="middle"><small>write-only key word 3 (LSB)</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x020</code></small></td><td align="center" valign="middle"><small><code>din</code></small></td><td align="center" valign="middle"><small>input data block / SHA-256 512-bit message block</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x060</code></small></td><td align="center" valign="middle"><small><code>dout</code></small></td><td align="center" valign="middle"><small>output ciphertext / plaintext / SHA-256 digest</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x0F4</code></small></td><td align="center" valign="middle"><small><code>arch_id</code></small></td><td align="center" valign="middle"><small>architecture identifier</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x0F8</code></small></td><td align="center" valign="middle"><small><code>cap</code></small></td><td align="center" valign="middle"><small>hardware capability mask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x0FC</code></small></td><td align="center" valign="middle"><small><code>version</code></small></td><td align="center" valign="middle"><small>IP version</small></td></tr>
</table>
</div>

</details>

<hr>

<h3>Usage</h3>

```console
$ ran lint crypto
$ ran test crypto
$ ran export crypto -f rdl
```

<hr>

<h3>License</h3>

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
