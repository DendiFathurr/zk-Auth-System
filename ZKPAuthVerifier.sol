// SPDX-License-Identifier: MIT
pragma solidity >=0.7.0 <0.9.0;

contract Groth16Verifier {
    // Scalar field size
    uint256 constant r    = 21888242871839275222246405745257275088548364400416034343698204186575808495617;
    // Base field size
    uint256 constant q   = 21888242871839275222246405745257275088696311157297823662689037894645226208583;

    // Verification Key data
    uint256 constant alphax  = 15884283298511936266545610738888364893843757192230698197110032381234172070068;
    uint256 constant alphay  = 8748283404110422941463488445545855698868946538057133866436784612130806786211;
    uint256 constant betax1  = 7618039920846140548020448558758585417715843708041724305898850315681390073946;
    uint256 constant betax2  = 2093682392950681019406202845110009695009689658188876067486941923393603419007;
    uint256 constant betay1  = 10117727152699680308301879603630677148132764656364603385359346094876460668442;
    uint256 constant betay2  = 13387696373216911313024543088516770698969960276841968272653297569627890035084;
    uint256 constant gammax1 = 11559732032986387107991004021392285783925812861821192530917403151452391805634;
    uint256 constant gammax2 = 10857046999023057135944570762232829481370756359578518086990519993285655852781;
    uint256 constant gammay1 = 4082367875863433681332203403145435568316851327593401208105741076214120093531;
    uint256 constant gammay2 = 8495653923123431417604973247489272438418190587263600148770280649306958101930;
    uint256 constant deltax1 = 2891764971071975776843375967306996377087169638969593522535403435954437174752;
    uint256 constant deltax2 = 18104647980088357746705327667014012117083671492260338810722098429910804584645;
    uint256 constant deltay1 = 11533274857260321924600791034025523504595110060159344826036918258620701452092;
    uint256 constant deltay2 = 19588942303744127944329613394884499575478608865021597289161637008271127417651;

    uint256 constant IC0x = 1780138292630107366620406130399239305533822463973977075214464334866536465947;
    uint256 constant IC0y = 15709707949912871247751607368071724794817161873136922095244638015674891772483;

    uint256 constant IC1x = 10865113002465313338623190590789369409111396957252942652963709889530184526438;
    uint256 constant IC1y = 7627924239042130646877826783694148773340929304784555771176576096225469540185;

    // Memory data
    uint16 constant pVk = 0;
    uint16 constant pPairing = 128;
    uint16 constant pLastMem = 896;

    function verifyProof(
        uint[2] calldata _pA,
        uint[2][2] calldata _pB,
        uint[2] calldata _pC,
        uint[1] calldata _pubSignals
    ) public view returns (bool) {
        assembly {
            function checkField(v) {
                if iszero(lt(v, r)) {
                    mstore(0, 0)
                    return(0, 0x20)
                }
            }

            // G1 function to multiply a G1 value(x,y) to value in an address
            function g1_mulAccC(pR, x, y, s) {
                let success
                let mIn := mload(0x40)
                mstore(mIn, x)
                mstore(add(mIn, 32), y)
                mstore(add(mIn, 64), s)

                success := staticcall(sub(gas(), 2000), 7, mIn, 96, mIn, 64)

                if iszero(success) {
                    mstore(0, 0)
                    return(0, 0x20)
                }

                mstore(add(mIn, 64), mload(pR))
                mstore(add(mIn, 96), mload(add(pR, 32)))

                success := staticcall(sub(gas(), 2000), 6, mIn, 128, pR, 64)

                if iszero(success) {
                    mstore(0, 0)
                    return(0, 0x20)
                }
            }

            function checkPairing(pA, pB, pC, pubSignals, pMem) -> isOk {
                let _pPairing := add(pMem, pPairing)
                let _pVk := add(pMem, pVk)

                mstore(_pVk, IC0x)
                mstore(add(_pVk, 32), IC0y)

                // Compute the linear combination vk_x
                g1_mulAccC(_pVk, IC1x, IC1y, calldataload(add(pubSignals, 0)))

                // -A
                mstore(_pPairing, calldataload(pA))
                mstore(add(_pPairing, 32), mod(sub(q, calldataload(add(pA, 32))), q))

                // B
                mstore(add(_pPairing, 64), calldataload(pB))
                mstore(add(_pPairing, 96), calldataload(add(pB, 32)))
                mstore(add(_pPairing, 128), calldataload(add(pB, 64)))
                mstore(add(_pPairing, 160), calldataload(add(pB, 96)))

                // alpha1
                mstore(add(_pPairing, 192), alphax)
                mstore(add(_pPairing, 224), alphay)

                // beta2
                mstore(add(_pPairing, 256), betax1)
                mstore(add(_pPairing, 288), betax2)
                mstore(add(_pPairing, 320), betay1)
                mstore(add(_pPairing, 352), betay2)

                // vk_x
                mstore(add(_pPairing, 384), mload(add(pMem, pVk)))
                mstore(add(_pPairing, 416), mload(add(pMem, add(pVk, 32))))

                // gamma2
                mstore(add(_pPairing, 448), gammax1)
                mstore(add(_pPairing, 480), gammax2)
                mstore(add(_pPairing, 512), gammay1)
                mstore(add(_pPairing, 544), gammay2)

                // C
                mstore(add(_pPairing, 576), calldataload(pC))
                mstore(add(_pPairing, 608), calldataload(add(pC, 32)))

                // delta2
                mstore(add(_pPairing, 640), deltax1)
                mstore(add(_pPairing, 672), deltax2)
                mstore(add(_pPairing, 704), deltay1)
                mstore(add(_pPairing, 736), deltay2)

                let success := staticcall(sub(gas(), 2000), 8, _pPairing, 768, _pPairing, 0x20)
                isOk := and(success, mload(_pPairing))
            }

            let pMem := mload(0x40)
            mstore(0x40, add(pMem, pLastMem))

            // Validate that all evaluations ∈ F
            checkField(calldataload(add(_pubSignals, 0)))

            // Validate all evaluations
            let isValid := checkPairing(_pA, _pB, _pC, _pubSignals, pMem)
            mstore(0, isValid)
            return(0, 0x20)
        }
    }
}

contract ZKPAuthVerifier is Groth16Verifier {
    // Mapping from wallet address to registered Poseidon password hash
    mapping(address => uint256) public registeredUsers;

    event UserRegistered(address indexed user, uint256 publicHash);
    event UserLoggedIn(address indexed user, bool success);

    // Register the sender's address with the Poseidon password hash
    function registerUser(uint256 _publicHash) public {
        require(_publicHash != 0, "Public hash cannot be zero");
        registeredUsers[msg.sender] = _publicHash;
        emit UserRegistered(msg.sender, _publicHash);
    }

    // Verify proof and log in the user
    // The _pubSignals[0] is the publicHash
    function loginUser(
        uint[2] calldata _pA,
        uint[2][2] calldata _pB,
        uint[2] calldata _pC,
        uint[1] calldata _pubSignals
    ) public returns (bool) {
        address user = msg.sender;
        uint256 registeredHash = registeredUsers[user];
        require(registeredHash != 0, "User wallet not registered");
        require(_pubSignals[0] == registeredHash, "Proof publicHash does not match registered hash");

        bool isValid = verifyProof(_pA, _pB, _pC, _pubSignals);
        emit UserLoggedIn(user, isValid);
        return isValid;
    }
}
