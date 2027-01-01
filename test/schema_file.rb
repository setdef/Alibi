# frozen_string_literal: true

# The KDL Schema that the project ships, read with Alibi's reader of KDL: the nodes it lists, and what it asks of each.
module SchemaFile
  PATH = File.expand_path("../schemas/alibi-file.kdl-schema.kdl", __dir__)
  private_constant(:PATH)

  # A `node` of the schema.
  class Node
    def initialize(kdl)
      @kdl = kdl
    end

    def name
      @kdl.entries.first.value.as_string
    end

    def required?
      !rule(@kdl, "min").nil?
    end

    def once?
      !rule(@kdl, "max").nil?
    end

    def type
      rule(value, "type").first.value.as_string
    end

    def enum
      rule(value, "enum").first.value.as_integer
    end

    def least
      rule(value, ">=").first.value.as_integer
    end

    # The schema's pattern is PCRE, where ^ and $ are the ends of the text, and in Ruby they are the ends of a line.
    def regexp
      source = rule(value, "pattern").first.value.as_string
      Regexp.new(source.sub(/\A\^/, "\\A").sub(/\$\z/, "\\z"))
    end

    def accepts?(text)
      least_length = rule(value, "min-length")
      return text.length >= least_length.first.value.as_integer if least_length

      regexp.match?(text)
    end

    def names
      children.map(&:name)
    end

    def node(name)
      children.find { |child| child.name == name }
    end

    def named(*names)
      names.map { |name| node(name) }
    end

    private def children
      SchemaFile.nodes_in(child(@kdl, "children"))
    end

    private def value
      child(@kdl, "value")
    end

    private def rule(kdl, name)
      child(kdl, name)&.entries
    end

    private def child(kdl, name)
      kdl.children.nodes.find { |node| node.name.value == name }
    end
  end

  # The whole schema, as the node that holds the top nodes of an alibi file.
  class Document
    def initialize(kdl)
      @kdl = kdl
    end

    def names
      children.map(&:name)
    end

    def node(name)
      children.find { |child| child.name == name }
    end

    private def children
      SchemaFile.nodes_in(@kdl)
    end
  end

  def self.top
    Document.new(Alibi::AlibiFile::KdlReader.new(File.read(PATH)).nodes.first)
  end

  def self.alibi
    top.node("alibi")
  end

  # Every node the schema lists, those of an alibi included.
  def self.nodes
    at_top = top.names.map { |name| top.node(name) }
    at_top + alibi.named(*alibi.names)
  end

  def self.nodes_in(kdl)
    kdl.children.nodes.filter_map { |node| Node.new(node) if node.name.value == "node" }
  end
end
