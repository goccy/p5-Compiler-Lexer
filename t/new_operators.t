use strict;
use warnings;
use Compiler::Lexer;
use Compiler::Lexer::Constants;
use Test::More;

sub tokens {
    my ($src) = @_;
    my $tokens = Compiler::Lexer->new('-')->tokenize($src);
    return [ map { [ $_->name, $_->data ] } @$tokens ];
}

is_deeply(tokens('while (<<>>) { 1 }'), [
    [WhileStmt => 'while'], [LeftParenthesis => '('], [DoubleDiamond => '<<>>'],
    [RightParenthesis => ')'], [LeftBrace => '{'], [Int => '1'], [RightBrace => '}'],
], 'double diamond');

is_deeply(tokens('my $x = $a ^^ $b;'), [
    [VarDecl => 'my'], [LocalVar => '$x'], [Assign => '='],
    [GlobalVar => '$a'], [LogicalXOr => '^^'], [GlobalVar => '$b'], [SemiColon => ';'],
], 'logical xor');

is_deeply(tokens('$x ^^= 1;'), [
    [GlobalVar => '$x'], [LogicalXOrEqual => '^^='], [Int => '1'], [SemiColon => ';'],
], 'logical xor assignment');

is_deeply(tokens('$y = $a ^ $b; $y ^= 1; $z = 1 << 2 >> 1;'), [
    [GlobalVar => '$y'], [Assign => '='], [GlobalVar => '$a'], [BitXOr => '^'], [GlobalVar => '$b'], [SemiColon => ';'],
    [Var => '$y'], [NotBitEqual => '^='], [Int => '1'], [SemiColon => ';'],
    [GlobalVar => '$z'], [Assign => '='], [Int => '1'], [LeftShift => '<<'], [Int => '2'], [RightShift => '>>'], [Int => '1'], [SemiColon => ';'],
], 'existing operators are not changed');

my $tokens = Compiler::Lexer->new('-')->tokenize('$a ^^ $b');
is($tokens->[1]->type, Compiler::Lexer::TokenType::T_LogicalXOr, 'type constant');

done_testing;
