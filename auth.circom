pragma circom 2.0.0;

// Mengambil template fungsi hash Poseidon dari library circomlib yang tadi di-install
include "./node_modules/circomlib/circuits/poseidon.circom";

template AuthCircuit() {
    // Private Input: Password yang dimasukkan user saat login (Server/Verifier TIDAK BOLEH tahu ini)
    signal input password;

    // Public Input: Hash password yang sudah terdaftar di sistem/blockchain saat register
    signal input publicHash;

    // Inisialisasi komponen hashing Poseidon dengan 1 inputan yaitu 'password'
    component hasher = Poseidon(1);
    hasher.inputs[0] <== password;

    // Constraint (Validasi): Memastikan hasil hash dari password SAMA DENGAN publicHash
    hasher.out === publicHash;
}

// Menentukan komponen utama dan mendefinisikan publicHash sebagai public signal
component main {public [publicHash]} = AuthCircuit();
