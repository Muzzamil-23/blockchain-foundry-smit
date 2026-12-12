# Foundry Blockchain Assignments

One beginner-friendly Foundry project containing 17 Solidity assignments.

## Project structure

```text
src/
  basics/       HelloWorld, FundMe, Counter
  evm/          Bank, StorageLogic, StorageProxy
  signatures/   EIP191Verifier, EIP712Verifier
  tokens/       ERC-20, NFT, EIP-3009, stable coin, WETH, UUPS
  wallet/       MultiSigWallet
  crosschain/   Custom CCIP and Chainlink CCIP
  interfaces/   Custom CCIP interface

test/
  basics/
  evm/
  signatures/
  tokens/
  wallet/
  crosschain/
  mocks/        MockCCIPRouter

script/
  basics/
  evm/
  signatures/
  tokens/
  wallet/
  crosschain/
```

## Setup

```bash
forge init --force .
forge install foundry-rs/forge-std --no-commit
forge install OpenZeppelin/openzeppelin-contracts --no-commit
forge install OpenZeppelin/openzeppelin-contracts-upgradeable --no-commit
forge install smartcontractkit/chainlink-ccip --no-commit
cp .env.example .env
```

The project uses Solidity 0.8.24 because the installed OpenZeppelin 5.7
dependencies require it. The source contracts use `^0.8.20` compatibility.

## Build, test, and format

```bash
forge build
forge test
forge test -vvvv
forge fmt
```

The full test suite was executed with `forge test`: 55 tests passed.

## Deploy

Load `.env`, then run one script:

```bash
set -a
source .env
set +a

forge script script/basics/DeployHelloWorld.s.sol:DeployHelloWorld --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/tokens/DeployMuzzamilToken.s.sol:DeployMuzzamilToken --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/tokens/DeployMuzzamilNFT.s.sol:DeployMuzzamilNFT --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/basics/DeployFundMe.s.sol:DeployFundMe --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/evm/DeployBank.s.sol:DeployBank --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/basics/DeployCounter.s.sol:DeployCounter --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/evm/DeployStorageProxy.s.sol:DeployStorageProxy --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/signatures/DeployEIP191.s.sol:DeployEIP191 --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/signatures/DeployEIP712.s.sol:DeployEIP712 --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/tokens/DeployEIP3009.s.sol:DeployEIP3009 --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/tokens/DeployMuzzamilUSD.s.sol:DeployMuzzamilUSD --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/tokens/DeployWETH.s.sol:DeployWETH --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/tokens/DeployBox.s.sol:DeployBox --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/tokens/DeployMuzzamilUSDV1.s.sol:DeployMuzzamilUSDV1 --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/wallet/DeployMultiSigWallet.s.sol:DeployMultiSigWallet --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/crosschain/DeployCustomCCIP.s.sol:DeployCustomCCIP --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
forge script script/crosschain/DeployChainlinkCCIP.s.sol:DeployChainlinkCCIP --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
```

For local deployment, use `anvil` in another terminal and set
`RPC_URL=http://127.0.0.1:8545`.

## Assignment notes

1. **Foundry setup:** `HelloWorld` stores and updates a string.
2. **MuzzamilToken:** ERC-20 with initial supply, owner-only minting, and public
   burning. `onlyOwner` prevents unauthorized minting.
3. **MuzzamilNFT:** ERC-721 minting uses unique token IDs. `tokenURI` combines
   the base URI and token ID.
4. **FundMe:** `deposit()` tracks each address. `withdraw()` is owner-only and
   protected by `ReentrancyGuard`.
5. **Bank:** `deposit()` updates balances; `withdraw()` uses `address.call`
   after updating state and uses `ReentrancyGuard`.
6. **Counter:** Unit tests, fuzz tests, and an invariant test compare the
   contract value with the handler's expected value.
7. **Delegated call:** `StorageProxy` stores implementation/owner in named
   slots and delegates calls to `StorageLogic`. Storage layout must remain
   compatible during upgrades.
8. **EIP-191:** `getMessageHash()` adds the personal-sign prefix.
   `recoverSigner()` calls `ecrecover`.
9. **EIP-712:** `domainSeparator()`, `structHash()`, and
   `hashTypedData()` build typed data; `ECDSA.recover` verifies it.
10. **EIP-3009:** Authorization signatures include `validAfter`,
    `validBefore`, and a nonce. A nonce becomes used before the token transfer,
    preventing replay.
11. **MuzzamilUSD:** Educational ERC-20 with owner minting, public burning, and
    pause/unpause. It does not claim real USD backing.
12. **WETH:** `deposit()` mints 1 WETH per 1 ETH. `withdraw()` burns WETH
    before sending ETH. The external call is protected by `ReentrancyGuard`.
13. **UUPS Box:** `BoxV1` initializes storage and authorizes upgrades.
    `BoxV2` adds `increment()` and preserves the V1 value.
14. **Custom stable UUPS:** V1 has upgradeable ERC-20/pause/owner behavior.
    V2 adds `mintLimit` and a reinitializer.
15. **MultiSigWallet:** Owners submit, confirm, revoke, and execute. The
    wallet sets `executed` before calling a destination and uses
    `ReentrancyGuard`.
16. **Custom CCIP:** This is a local educational simulation. The source emits
    a nonce-based message ID; the destination checks relayer, sender, chain,
    and replay state.
17. **Chainlink CCIP:** The sender uses official `IRouterClient` and `Client`
    libraries. The receiver extends official `CCIPReceiver` and validates
    source chain and sender. Local tests use `MockCCIPRouter`.

## Security notes

- Reentrancy: update state before external calls and use `ReentrancyGuard`.
- Access control: owner-only administrative functions use `Ownable`.
- Signatures: validate signer, time bounds, chain/domain, nonce, and signature
  length. EIP-3009 and EIP-712 use replay protection.
- Proxy upgrades: preserve storage layout and authorize upgrades. Never deploy
  an implementation without checking its storage layout.
- MultiSig: arbitrary destination calls are intentionally powerful; production
  systems should validate destinations and use a reviewed execution policy.
- Custom CCIP is not a production bridge. It has no cryptographic proof,
  off-chain relayer security, finality, or fraud detection.
- Chainlink CCIP requires real router addresses and chain selectors for a
  production network. The local mock only demonstrates the call flow.
