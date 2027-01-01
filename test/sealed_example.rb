# frozen_string_literal: true

module SealedExample
  DIGEST = "sha256:df248527e21fbe2a3c68871ec2ac50f367c675415d7deaa460e7e09b26cd72b1"

  # A text file, since its snippet has a directive that .config/alibi/ bans in Ruby files.
  FILE = File.read(File.expand_path("fixtures/sealed_example.txt", __dir__)).freeze

  ABOVE = FILE.delete_suffix("seal \"#{DIGEST}\"\n").freeze

  public_constant(:ABOVE, :DIGEST, :FILE)
end
