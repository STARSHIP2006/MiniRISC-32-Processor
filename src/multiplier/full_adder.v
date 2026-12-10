module half_adder(input wire A, input wire B, output wire Sum, output wire Carry);
    assign Sum = A ^ B;
    assign Carry = A & B;
endmodule

module full_adder(
    input wire A, 
    input wire B, 
    input wire Cin, 
    output wire Sum,
    output wire Cout
);
    wire i_sum, carry1, carry2;
    half_adder ha1(.A(A), .B(B), .Sum(i_sum), .Carry(carry1));
    half_adder ha2(.A(i_sum), .B(Cin), .Sum(Sum), .Carry(carry2));
    assign Cout = carry1 | carry2;
endmodule
