{
  version = "0.1.1";

  # Flat SHA-256 of the platform notice, public archive and executable member.
  platforms = {
    x86_64-linux = {
      notice = "d30035ade62ad4f39f31159c7a919f09ad33cee8494f8cdf01e6a5e092361d24";
      programs = {
        peerunlock = {
          archive = "0270e75201d1342f62b06da61a6c77801e4111539cd70d122c670ab1aae472c5";
          executable = "c69c994ae6e752f2e45191329abd815359842b6ddd9315f7892a87eecbcfa466";
        };
        peerunlockd = {
          archive = "57bf54e64da9c7a48a96e996589d4265b7e7b78662a67070b2330555de398864";
          executable = "adb0ba043302a4c18d17a99ee579df734ce72bbfa89c2d829d0ced564cca925a";
        };
      };
    };
    aarch64-linux = {
      notice = "865b7cfa48a8d9a60f911d17ac64084f007f5fa1bc2749c3ee21a884a98188d3";
      programs = {
        peerunlock = {
          archive = "cbc6fb70564b5c34d582c4a1d4be41ac19c0db51af43861b7100fa227f4c9474";
          executable = "d9fb28a1f95cf2caf3d90e2858c3fa47c5239013687346aecf6f268d67ccbfce";
        };
        peerunlockd = {
          archive = "be9fce7aaa72b6f12009d33a4cd33f1609c04c27210760c5aff04c8ed4d20b8f";
          executable = "178859c652bef6ea86bb36212b38267168aa70bd1041decba09bee1d4a1f9403";
        };
      };
    };
    aarch64-darwin = {
      notice = "9d4950882ba57c5c1daec119c304d6dae7f39770284bca2d6a4ecf4b33d27ded";
      programs = {
        peerunlock = {
          archive = "023117fdb62fb1dd85a77f4769d10177a58e42b0e708e74223aa91d5267b1db2";
          executable = "c96ef535bb86be045b7e497421f595be5d3867bf2abe82082abcfbf0a7d5d970";
        };
      };
    };
  };
}
