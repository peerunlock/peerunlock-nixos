{
  version = "0.1.2";

  # Flat SHA-256 of the platform notice, public archive and executable member.
  platforms = {
    x86_64-linux = {
      notice = "d30035ade62ad4f39f31159c7a919f09ad33cee8494f8cdf01e6a5e092361d24";
      programs = {
        peerunlock = {
          archive = "5ce9eeeae302329be9fdfc09b879719da857f85126d4153079d87528d5dbff32";
          executable = "17a1ec3c4aa5cf5dacba1e7f6d9b02954950df3ef08573ccd593fb8ac99d1bcb";
        };
        peerunlockd = {
          archive = "db1363ad2d859242f066e5561443c968629e08d91cde88a6e6a583c5d78aeeae";
          executable = "ff0fc7d4c10f75462386918938937d922bb7fdbc65dcc0e8da2e32ec60888360";
        };
      };
    };
    aarch64-linux = {
      notice = "865b7cfa48a8d9a60f911d17ac64084f007f5fa1bc2749c3ee21a884a98188d3";
      programs = {
        peerunlock = {
          archive = "413368a847f31f3071e0ce88d89458e9f70ef8ddbf6f58b76fd57fe11c32f5f4";
          executable = "7f0cd71398c6488c19ad0d0115bb11d01fa69c6cbd519d8b327d6185a5da1e53";
        };
        peerunlockd = {
          archive = "75e2ffdca09c52f24a740d9211163a186baf7f8a17624af754050f618be5980b";
          executable = "85a38f8131efaf3bd9a2a5a2aa074969ca2bfd19794111ea1264483365af6106";
        };
      };
    };
    aarch64-darwin = {
      notice = "9d4950882ba57c5c1daec119c304d6dae7f39770284bca2d6a4ecf4b33d27ded";
      programs = {
        peerunlock = {
          archive = "7511e83d108fa9915c28171fc1b30840faf4bc764617b41cdc00c11295337458";
          executable = "266dd36619b05d874c17ce4b784d291215a339f8555fec24119d87eaa867e79e";
        };
      };
    };
  };
}
