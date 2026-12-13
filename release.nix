{
  version = "0.1.3";

  # Flat SHA-256 of the platform notice, public archive and executable member.
  platforms = {
    x86_64-linux = {
      notice = "ccfaa837e9018d16b5c72bc2a8fff893cbcbad60569111c59debf650be8197bd";
      programs = {
        peerunlock = {
          archive = "d28b886a86da08965b4c473c0e1776bc2680b2a46a3a22cc986c3d3f08e489f7";
          executable = "98782e7be4e6b0a58061fa2e007726446895dfcb98a4067b1d6f6273cc64cb97";
        };
        peerunlockd = {
          archive = "259270e2da6a86f7aa560a6b14bc503c8dd087293a02c5fd2f32f2072c4376be";
          executable = "f574a357e1e3466e7036284ba036cb16da63490d9713e09678c3a4c99b80e748";
        };
      };
    };
    aarch64-linux = {
      notice = "c3e8dd0b6331f592cd66e7211626c32e4c482b0657379186081a4e3123fc3478";
      programs = {
        peerunlock = {
          archive = "88df8bcddcfdf5859b93d33a6d1c178cb07ed7b78da47563984e567b5b423b19";
          executable = "b983c5dab3a371b030f459bf0a232aa5e69e4f4a5ebd5a307b7d5e4bce630582";
        };
        peerunlockd = {
          archive = "c0a62ae851317f73d087dcfa8c2efcbc0fbe0ff09dfc40a0dc67585fd38e10db";
          executable = "c2922f4eeea6935509addc539fa80575b1148bde2e54293cc2d742066e623cec";
        };
      };
    };
    aarch64-darwin = {
      notice = "57061cf21c24562d581b05bf944b185666b2656055c770984753b67d08fefaca";
      programs = {
        peerunlock = {
          archive = "191ff2d871c9ce84c870662550374ac935df630038fa3bea75b526b20dcdd61e";
          executable = "1df33e226f898962109418cb9c9f552eba9b31c700bd6b11164e87b2f4f95e82";
        };
      };
    };
  };
}
