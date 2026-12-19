use strict;
use warnings;
use Compiler::Lexer;
use Test::More;

sub tokens {
    my ($src) = @_;
    my $tokens = Compiler::Lexer->new('-')->tokenize($src);
    return [ map { [ $_->name, $_->data ] } @$tokens ];
}

is_deeply(tokens('sub f :prototype($) ($x) { }'), [
    [FunctionDecl => 'sub'], [Function => 'f'], [Colon => ':'], [Key => 'prototype'],
    [LeftParenthesis => '('], [Prototype => '$'], [RightParenthesis => ')'],
    [LeftParenthesis => '('], [GlobalVar => '$x'], [RightParenthesis => ')'],
    [LeftBrace => '{'], [RightBrace => '}'],
], ':prototype($) followed by a signature');

is_deeply(tokens('sub g :prototype($$;@) { 1 }'), [
    [FunctionDecl => 'sub'], [Function => 'g'], [Colon => ':'], [Key => 'prototype'],
    [LeftParenthesis => '('], [Prototype => '$$;@'], [RightParenthesis => ')'],
    [LeftBrace => '{'], [Int => '1'], [RightBrace => '}'],
], ':prototype with several characters');

my $anon = tokens('my $h = sub :prototype(&@) { };');
is_deeply([ grep { $_->[0] eq 'Prototype' } @$anon ], [[Prototype => '&@']], 'anonymous sub');

is_deeply(tokens('my $x = $c ? 1 : prototype($y);'), [
    [VarDecl => 'my'], [LocalVar => '$x'], [Assign => '='], [GlobalVar => '$c'],
    [ThreeTermOperator => '?'], [Int => '1'], [Colon => ':'], [Key => 'prototype'],
    [LeftParenthesis => '('], [GlobalVar => '$y'], [RightParenthesis => ')'], [SemiColon => ';'],
], 'the prototype() builtin is not changed');

done_testing;
