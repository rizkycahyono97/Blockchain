# MyToken ERC-20 Project

Project Foundry untuk kontrak token Ethereum sederhana bernama **My Token (MTK)**. Implementasi ini menyediakan metadata token, supply awal, transfer, approval, dan `transferFrom`, beserta test unit dan deployment script.

> Kontrak ini merupakan implementasi ERC-20 yang disederhanakan dan belum menggunakan OpenZeppelin ERC20. Kontrak belum mendefinisikan `decimals()`; seluruh `value` dihitung dalam satuan unit kontrak secara langsung.

## Fitur

- Nama token: `My Token`
- Symbol: `MTK`
- Supply awal dapat ditentukan saat deployment
- Default supply awal: `1000`
- Transfer token antar address
- Approval batas penggunaan token oleh spender
- Transfer token atas nama owner melalui `transferFrom`
- Event `Transfer` dan `Approval`
- Revert khusus untuk address tidak valid, saldo tidak cukup, dan allowance tidak cukup

## Struktur Project

```text
.
├── src/
│   └── MyToken.sol                 # Implementasi kontrak MyToken
├── script/
│   └── DeployMyToken.s.sol        # Deployment script
├── test/
│   ├── MyToken.t.sol              # Test metadata, mint internal, dan supply
│   ├── MyTokenTransfer.t.sol      # Test transfer dan validasi saldo/address
│   └── MyTokenAllowance.t.sol     # Test approval dan transferFrom
├── lib/                            # Dependencies, termasuk forge-std
├── foundry.toml                    # Konfigurasi Foundry
└── .github/workflows/test.yml      # CI build, format, dan test
```

## Persyaratan

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
  - `forge`
  - `cast`
  - `anvil`
- Git
- RPC endpoint jika melakukan deployment ke network publik atau testnet
- Private key wallet untuk deployment ke RPC (gunakan akun khusus untuk testing)

Periksa Foundry:

```shell
forge --version
cast --version
anvil --version
```

## Instalasi

Clone repository dan masuk ke folder project:

```shell
git clone <URL_REPOSITORY>
cd ERC-20
```

Jika dependency submodule belum tersedia:

```shell
forge install
```

Dependencies juga dapat disinkronkan ulang dengan:

```shell
forge build
```

## Build

Kompilasi seluruh kontrak:

```shell
forge build
```

Build beserta ukuran kontrak:

```shell
forge build --sizes
```

## Testing

Jalankan semua test:

```shell
forge test
```

Menampilkan detail test:

```shell
forge test -vvv
```

Menjalankan satu file test:

```shell
forge test --match-path test/MyTokenTransfer.t.sol -vvv
```

Menjalankan satu test berdasarkan nama:

```shell
forge test --match-test test_ApprovalSetsAllowanceAndEmitsEvent -vvv
```

Cakupan testing meliputi:

- Metadata nama dan symbol
- Supply awal dan pencatatan saldo deployer
- Mint internal beserta event
- Transfer antar address
- Penolakan saldo tidak cukup dan address nol
- Approval dan penggantian nilai allowance
- `transferFrom` beserta pengurangan allowance
- Penolakan allowance dan saldo yang tidak cukup

Periksa format source code:

```shell
forge fmt --check
```

Otomatis format source code:

```shell
forge fmt
```

## Menjalankan Node Lokal

Terminal 1 — jalankan Anvil:

```shell
anvil
```

Anvil menyediakan 10 akun development beserta private key. Node default tersedia di `http://127.0.0.1:8545` dengan chain ID `31337`.

Terminal 2 — deployment ke Anvil:

```shell
forge script script/DeployMyToken.s.sol:DeployMyToken \
  --rpc-url http://127.0.0.1:8545 \
  --private-key <ANVIL_PRIVATE_KEY> \
  --broadcast
```

Supply awal default adalah `1000`. Untuk menentukan supply awal:

```shell
INITIAL_SUPPLY=5000 forge script script/DeployMyToken.s.sol:DeployMyToken \
  --rpc-url http://127.0.0.1:8545 \
  --private-key <ANVIL_PRIVATE_KEY> \
  --broadcast
```

## Deployment ke RPC

Dry-run/simulasi deployment tanpa mengirim transaksi:

```shell
forge script script/DeployMyToken.s.sol:DeployMyToken \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY
```

Deployment sebenarnya:

```shell
INITIAL_SUPPLY=1000 forge script script/DeployMyToken.s.sol:DeployMyToken \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast
```

Tambahkan `--verify --etherscan-api-key $ETHERSCAN_API_KEY` jika network dan explorer mendukung verifikasi otomatis.

## Variabel Lingkungan

| Variabel | Kebutuhan | Deskripsi |
|---|---|---|
| `INITIAL_SUPPLY` | Opsional | Supply awal token; default `1000` |
| `RPC_URL` | Untuk deployment | Endpoint RPC jaringan tujuan |
| `PRIVATE_KEY` | Untuk deployment | Private key deployer; jangan commit ke Git |
| `ETHERSCAN_API_KEY` | Opsional | API key untuk verifikasi kontrak |

Disarankan menggunakan `.env` dan memuatnya sebelum menjalankan command:

```shell
cp .env.example .env
source .env
```

Jangan commit private key atau secret RPC. File `.env` sudah diabaikan oleh `.gitignore`.

## Interaksi dengan Cast

Ganti `<CONTRACT_ADDRESS>` dengan address hasil deployment.

```shell
# Melihat symbol
cast call <CONTRACT_ADDRESS> "symbol()(string)" --rpc-url $RPC_URL

# Melihat supply awal
cast call <CONTRACT_ADDRESS> "totalSupply()(uint256)" --rpc-url $RPC_URL

# Melihat saldo address
cast call <CONTRACT_ADDRESS> "balanceOf(address)(uint256)" <ADDRESS> --rpc-url $RPC_URL

# Transfer token
cast send <CONTRACT_ADDRESS> \
  "transfer(address,uint256)(bool)" <TO_ADDRESS> 100 \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY

# Memberikan allowance
cast send <CONTRACT_ADDRESS> \
  "approve(address,uint256)(bool)" <SPENDER_ADDRESS> 500 \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY

# Melihat allowance
cast call <CONTRACT_ADDRESS> \
  "allowance(address,address)(uint256)" <OWNER_ADDRESS> <SPENDER_ADDRESS> \
  --rpc-url $RPC_URL
```

## Referensi API

| Function | Deskripsi |
|---|---|
| `totalSupply()` | Mengembalikan jumlah seluruh token yang pernah dibuat |
| `balanceOf(address)` | Mengembalikan saldo token sebuah address |
| `transfer(address,uint256)` | Mengirim token dari caller ke address tujuan |
| `approve(address,uint256)` | Mengatur allowance spender atas saldo caller |
| `allowance(address,address)` | Mengembalikan allowance owner untuk spender |
| `transferFrom(address,address,uint256)` | Mengirim token atas izin allowance |

## Keamanan

- Gunakan private key testnet atau Anvil untuk eksperimen
- Jangan commit `.env`, private key, mnemonic, atau API key
- Kontrak ini bersifat pembelajaran dan belum diaudit
- Implementasi custom ini belum menggunakan guard overflow modern yang ada pada library ERC-20 standar; Solidity 0.8+ tetap menyediakan pemeriksaan overflow/underflow bawaan
- Sebelum production, pertimbangkan OpenZeppelin ERC20, role/access control yang sesuai, pengujian audit, dan proses deployment terkontrol

## Continuous Integration

Workflow GitHub Actions menjalankan:

1. Format check dengan `forge fmt --check`
2. Build dan pengecekan ukuran kontrak dengan `forge build --sizes`
3. Semua test dengan `forge test -vvv`

Workflow dijalankan pada push, pull request, dan manual dispatch.
