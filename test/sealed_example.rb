# frozen_string_literal: true

# The alibi file that #14's design shows, with the seal that its design gives, kept in a text file that no alibi file's
# glob matches, since it holds a RuboCop directive in its snippet. The seal is the digest of the text above it, so a
# change to any byte of the file changes the seal.
module SealedExample
  DIGEST = "sha256:df248527e21fbe2a3c68871ec2ac50f367c675415d7deaa460e7e09b26cd72b1"

  FILE = File.read(File.expand_path("fixtures/sealed_example.txt", __dir__)).freeze

  ABOVE = FILE.delete_suffix("seal \"#{DIGEST}\"\n").freeze

  public_constant(:ABOVE, :DIGEST, :FILE)
end
