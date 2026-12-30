module multiplier(
    input logic [3:0] in_vector,
    input logic [2:0] weight,
    output logic [6:0] product
);
logic c2,c3,c4,s2,s3,s4;
half_adder compress_first_3(
    .a(in_vector[2]&weight[1]),.b(~(in_vector[1]&weight[2])),.s(s3),.c(c3)
);
half_adder compress_first_4(
    .a(in_vector[3]&weight[1]),.b(~(in_vector[2]&weight[2])),.c(c4),.s(s4)
);
full_adder compress_first_2(
    .a(in_vector[1]&weight[1]),.b(~(in_vector[0]&weight[2])),.cin(1'b1),.s(s2),.cout(c2)
);
logic c1_,c2_,c3_,c4_,c5_,s1_,s2_,s3_,s4_,s5_;
half_adder compress_second_1(
    .a(in_vector[1]&weight[0]),.b(in_vector[0]&weight[1]),.s(s1_),.c(c1_)
);
half_adder compress_second_2(
    .a(in_vector[2]&weight[0]),.b(s2),.s(s2_),.c(c2_)
);
full_adder compress_second_3(
    .a(in_vector[3]&weight[0]),.b(s3),.cin(c2),.cout(c3_),.s(s3_)
);
half_adder compress_second_4(
    .a(s4),.b(c3),.s(s4_),.c(c4_)
);
half_adder compress_second_5(
    .a(~(in_vector[3]&weight[2])),.b(c4),.s(s5_),.c(c5_)
);
logic [5:0] kogge_out;
_5bit_kogge final_sum(
    .a({1'b1,s5_,s4_,s3_,s2_}), .b({c5_,c4_,c3_,c2_,c1_}), .sum(kogge_out)
);

assign product={kogge_out[4:0],s1_,in_vector[0]&weight[0]};
endmodule