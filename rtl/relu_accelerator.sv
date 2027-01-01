module relu_accel(
    input logic [3:0] x0,x1,x2,
    input logic [2:0] w00,w01,w02,w10,w11,w12,
    output logic [8:0] relu0,relu1,
    output logic class_out
);
logic [6:0] w00x0,w01x1,w02x2,w10x0,w11x1,w12x2;
logic [8:0] z0,z1; //z0=w00x0+w01x1+w02x2, z1=w10x0+w11x1+w12x2
logic [6:0] sum_arr0,sum_arr1; logic [6:0] carry_arr0,carry_arr1;  //outputs of compression, input of kogge stone
multiplier m00x0(.in_vector(x0),.weight(w00),.product(w00x0));
multiplier m01x1(.in_vector(x1),.weight(w01),.product(w01x1 ));
multiplier m02x2(.in_vector(x2),.weight(w02),.product(w02x2));
multiplier m10x0(.in_vector(x0),.weight(w10),.product(w10x0));
multiplier m11x1(.in_vector(x1),.weight(w11),.product(w11x1));
multiplier m12x2(.in_vector(x2),.weight(w12),.product(w12x2));
//compressing the 3 number sum to 2, then using another kogge stone
full_adder z0_0(.a(w00x0[0]),.b(w01x1[0]),.cin(w02x2[0]),.s(sum_arr0[0]),.cout(carry_arr0[0]));
full_adder z0_1(.a(w00x0[1]),.b(w01x1[1]),.cin(w02x2[1]),.s(sum_arr0[1]),.cout(carry_arr0[1]));
full_adder z0_2(.a(w00x0[2]),.b(w01x1[2]),.cin(w02x2[2]),.s(sum_arr0[2]),.cout(carry_arr0[2]));
full_adder z0_3(.a(w00x0[3]),.b(w01x1[3]),.cin(w02x2[3]),.s(sum_arr0[3]),.cout(carry_arr0[3]));
full_adder z0_4(.a(w00x0[4]),.b(w01x1[4]),.cin(w02x2[4]),.s(sum_arr0[4]),.cout(carry_arr0[4]));
full_adder z0_5(.a(w00x0[5]),.b(w01x1[5]),.cin(w02x2[5]),.s(sum_arr0[5]),.cout(carry_arr0[5]));
full_adder z0_6(.a(w00x0[6]),.b(w01x1[6]),.cin(w02x2[6]),.s(sum_arr0[6]),.cout(carry_arr0[6]));

full_adder z1_0(.a(w10x0[0]),.b(w11x1[0]),.cin(w12x2[0]),.s(sum_arr1[0]),.cout(carry_arr1[0]));
full_adder z1_1(.a(w10x0[1]),.b(w11x1[1]),.cin(w12x2[1]),.s(sum_arr1[1]),.cout(carry_arr1[1]));
full_adder z1_2(.a(w10x0[2]),.b(w11x1[2]),.cin(w12x2[2]),.s(sum_arr1[2]),.cout(carry_arr1[2]));
full_adder z1_3(.a(w10x0[3]),.b(w11x1[3]),.cin(w12x2[3]),.s(sum_arr1[3]),.cout(carry_arr1[3]));
full_adder z1_4(.a(w10x0[4]),.b(w11x1[4]),.cin(w12x2[4]),.s(sum_arr1[4]),.cout(carry_arr1[4]));
full_adder z1_5(.a(w10x0[5]),.b(w11x1[5]),.cin(w12x2[5]),.s(sum_arr1[5]),.cout(carry_arr1[5]));
full_adder z1_6(.a(w10x0[6]),.b(w11x1[6]),.cin(w12x2[6]),.s(sum_arr1[6]),.cout(carry_arr1[6]));

_9bit_kogge z0_sum(.a({{2{sum_arr0[6]}},sum_arr0}),.b({carry_arr0[6],carry_arr0,1'b0}),.sum({1'bz,z0}),.cin(1'b0));
_9bit_kogge z1_sum(.a({{2{sum_arr1[6]}},sum_arr1}),.b({carry_arr1[6],carry_arr1,1'b0}),.sum({,z1}),.cin(1'b0));
logic [9:0] comparator_out;
assign relu0=z0[8]?9'b0:z0; assign relu1=z1[8]?9'b0:z1;
_9bit_kogge comparator(.a(relu0),.b(~relu1),.cin(1'b1),.sum(comparator_out));
assign class_out=comparator_out[8]; //class out=1 if relu1>relu0, 0 otherwise
endmodule