use strict;
use warnings;
use Compiler::Lexer;
use Test::More;

sub tokens {
    my ($src) = @_;
    my $tokens = Compiler::Lexer->new('-')->tokenize($src);
    return [ map { [ $_->name, $_->data ] } @$tokens ];
}

subtest 'bare tag' => sub {
    is_deeply(tokens(<<'SRC'), [
my $s = <<~EOT;
    hello
      world
    EOT
print 1;
SRC
        [VarDecl => 'my'], [LocalVar => '$s'], [Assign => '='],
        [LeftShift => '<<'], [BitNot => '~'], [HereDocumentBareTag => 'EOT'], [SemiColon => ';'],
        [HereDocument => "    hello\n      world\n"], [HereDocumentEnd => 'EOT'],
        [BuiltinFunc => 'print'], [Int => '1'], [SemiColon => ';'],
    ]);
};

subtest 'double quoted tag, tab indent' => sub {
    is_deeply(tokens(qq{my \$s = <<~"EOT";\n\t\$x\n\tEOT\nprint 1;\n}), [
        [VarDecl => 'my'], [LocalVar => '$s'], [Assign => '='],
        [LeftShift => '<<'], [BitNot => '~'], [HereDocumentTag => 'EOT'], [SemiColon => ';'],
        [HereDocument => "\t\$x\n"], [HereDocumentEnd => 'EOT'],
        [BuiltinFunc => 'print'], [Int => '1'], [SemiColon => ';'],
    ]);
};

subtest 'single quoted tag' => sub {
    is_deeply(tokens(qq{my \$s = <<~'EOT' . "x";\n  raw\n  EOT\nprint 1;\n}), [
        [VarDecl => 'my'], [LocalVar => '$s'], [Assign => '='],
        [LeftShift => '<<'], [BitNot => '~'], [HereDocumentRawTag => 'EOT'],
        [StringAdd => '.'], [String => 'x'], [SemiColon => ';'],
        [HereDocument => "  raw\n"], [HereDocumentEnd => 'EOT'],
        [BuiltinFunc => 'print'], [Int => '1'], [SemiColon => ';'],
    ]);
};

subtest 'indented terminator does not end a normal here-doc' => sub {
    is_deeply(tokens(qq{my \$s = <<EOT;\n  EOT\nEOT\nprint 1;\n}), [
        [VarDecl => 'my'], [LocalVar => '$s'], [Assign => '='],
        [LeftShift => '<<'], [HereDocumentBareTag => 'EOT'], [SemiColon => ';'],
        [HereDocument => "  EOT\n"], [HereDocumentEnd => 'EOT'],
        [BuiltinFunc => 'print'], [Int => '1'], [SemiColon => ';'],
    ]);
};

done_testing;
