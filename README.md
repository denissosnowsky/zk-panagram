compile circuit:
`nargo compile`

check and crate prover inputs placeholder:
`nargo check`

generate verification key with optimized hash for smart contract:
`bb write_vk --oracle_hash keccak -b ./target/zk_panagram.json -o ./target`

generate verification smart contract:
`bb write_solidity_verifier -k ./target/vk -o ./target/Verifier.sol`
