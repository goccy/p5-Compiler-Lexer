use strict;
use warnings;
use Compiler::Lexer;
use Test::More;

sub tokens {
    my ($src) = @_;
    my $tokens = Compiler::Lexer->new('-')->tokenize($src);
    return [ map { [ $_->name, $_->data ] } @$tokens ];
}

is_deeply(tokens('my $m = 0o755 + 0O17 + 0o1_7;'), [
    [VarDecl => 'my'], [LocalVar => '$m'], [Assign => '='],
    [Int => '0o755'], [Add => '+'], [Int => '0O17'], [Add => '+'], [Int => '0o1_7'], [SemiColon => ';'],
], '0o octal literals');

is_deeply(tokens('0x1F; 0b101; 017; 0;'), [
    [Int => '0x1F'], [SemiColon => ';'], [Int => '0b101'], [SemiColon => ';'],
    [Int => '017'], [SemiColon => ';'], [Int => '0'], [SemiColon => ';'],
], 'other integer literals are not changed');

done_testing;
