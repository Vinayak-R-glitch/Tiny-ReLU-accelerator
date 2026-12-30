module half_adder(
    input logic a,b,
    output logic s,c
);
assign s=a^b;
assign c=a&b;
endmodule

module full_adder(
    input logic a,b,cin,
    output logic s,cout
);
assign s=a^b^cin;
assign c=(a&b)|(cin&(a^b));
endmodule

module _5bit_kogge(
    input logic [4:0] a,
    input logic [4:0] b,      //cin has not been added as the version being used in the multiplier desnt require it
    output logic [5:0] sum
);
logic [4:0]g,p;   //generate and propagate signals for each bit individually
always_comb begin
    for (int i=0;i<5;i++) begin
        g[i]=a[i]&b[i];
        p[i]=a[i]^b[i];
    end
end
logic g10,g21,g32,g43,g42,g31,g20,g40,g30;
logic p10,p21,p32,p43,p42,p31,p20,p40,p30;
assign g10=g[1]|(g[0]&p[1]); assign g21=g[2]|(g[1]&p[2]); assign g32=g[3]|(g[2]&p[3]); assign g43=g[4]|(g[3]&p[4]);
assign p10=p[1]&p[0]; assign p21=p[2]&p[1]; assign p32=p[3]&p[2]; assign p43=p[4]&p[3];       //first layer of kogge stone

assign g20=g[2]|(g10&p[2]); assign g31=g[3]|(g21&p[3]); assign g42=g[4]|(g32&p[4]);
assign p20=p[2]&p10; assign p31=p[3]&p21; assign p42=p[4]&p32;          //second layer kogge stone

assign g40=g42|(g20&p42); assign g30=g31|(g10&p31);
assign p40=p42&p20; assign p30=p31&p10;  //third layer

logic [5:0] c_final;  assign c_final[0]=1'b0; 
assign c_final[1]=g[0];//its actually g0|cin&p0, since cin=0 this has been ignored
assign c_final[2]=g10; assign c_final[3]=g20; assign c_final[4]=g30; assign c_final[5]=g40;  

always_comb begin
    for (int i=0;i<5;i++) begin
        sum[i]=p[i]^c_final[i];
    end
    sum[5]=c_final[5];
end
endmodule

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

module _9bit_kogge(
    input [8:0] a,b,
    output [9:0] sum
);
logic [8:0]g,p;   //generate and propagate signals for each bit individually
always_comb begin
    for (int i=0;i<9;i++) begin
        g[i]=a[i]&b[i];
        p[i]=a[i]^b[i];
    end
end
logic g10,g21,g32,g43,g54,g65,g76,g87;
logic p10,p21,p32,p43,p54,p65,p76,p87;   //first layer
assign g10=g[1]|(g[0]&p[1]); assign g21=g[2]|(g[1]&p[2]); assign g32=g[3]|(g[2]&p[3]); assign g43=g[4]|(g[3]&p[4]);
assign g54=g[5]|(g[4]&p[5]); assign g65=g[6]|(g[5]&p[6]); assign g76=g[7]|(g[6]&p[7]); assign g87=g[8]|(g[7]&p[8]);

assign p10=p[1]&p[0]; assign p21=p[1]&p[2]; assign p32=p[3]&p[2]; assign p43=p[4]&p[3];
assign p54=p[5]&p[4]; assign p65=p[6]&p[5]; assign p76=p[7]&p[6]; assign p87=p[8]&p[7];

logic g20,g30,g41,g52,g63,g74,g85;
logic p20,p30,p41,p52,p63,p74,p85;
assign g20=g21|(g10&p21); assign g30=g32|(g10&p32); assign g41=g43|(g21&p43); assign g52=g54|(g32&p54);
assign g63=g65|(g43&p65); assign g74=g76|(g54&p76); assign g85=g87|(g65&p87);

assign p20=p21&p10; assign p30=p32&p10; assign p41=p43&p21; assign p52=p54&p32;
assign p63=p65&p43; assign p74=p76&p54; assign p85=p87&p65;

logic g40,g50,g60,g70,g81; logic p40,p50,p60,p70,p81;
assign g40=g41|(g10&p41); assign g50=g52|(g10&p52); assign g60=g63|(g20&p63);
assign g70=g74|(g30&p74); assign g81=g85|(g41&p85);

assign p40=p41&p10; assign p50=p52&p10; assign p60=p63&p20; assign p70=p74&p30; assign p81=p85&p41;

logic g80,p90; assign g80=g81|(g10&p81); assign p80=p81&p10;
logic [9:0] c_final; assign c_final={g80,g70,g60,g50,g40,g30,g20,g10,g[0],0};
always_comb begin
    for (int i=0;i<9;i++) begin
        sum[i]=p[i]^c[i];
    end
    sum[9]=c_final[9];
end
endmodule
module relu_accel(
    input logic [3:0] x0,x1,x2,
    input logic [2:0] w00,w01,w02,w10,w11,w12
    output logic relu0,relu1,class
);
logic [6:0] w00x0,w01x1,w02x2,w10x0,w11x1,w12x2;
logic [7:0] z0,z1; //z0=w00x0+w01x1+w02x2, z1=w10x0+w11x1+w12x2
logic [6:0] sum_arr0,sum_arr1; logic [6:0] carry_arr0,carry_arr1;  //outputs of compression, input of kogge stone
multiplier w00x0(.in_vector(x0),.weight(w00),.product(w00x0));
multiplier w01x1(.in_vector(x1),.weight(w01),.product(w01x1 ));
multiplier w00x0(.in_vector(x2),.weight(w02),.product(w02x2));
multiplier w00x0(.in_vector(x0),.weight(w10),.product(w10x0));
multiplier w00x0(.in_vector(x1),.weight(w11),.product(w11x1));
multiplier w00x0(.in_vector(x2),.weight(w12),.product(w12x2));
//compressing the 3 number sum to 2, then using another kogge stone
.full_adder z0_0(.a(w00x0[0]),.b(w01x1[0]),.cin(w02x2[0]),.s(sum_arr0[0]),.cout(carry_arr0[0]));
.full_adder z0_1(.a(w00x0[1]),.b(w01x1[1]),.cin(w02x2[1]),.s(sum_arr0[1]),.cout(carry_arr0[1]));
.full_adder z0_3(.a(w00x0[2]),.b(w01x1[2]),.cin(w02x2[2]),.s(sum_arr0[2]),.cout(carry_arr0[2]));
.full_adder z0_4(.a(w00x0[3]),.b(w01x1[3]),.cin(w02x2[3]),.s(sum_arr0[3]),.cout(carry_arr0[3]));
.full_adder z0_5(.a(w00x0[4]),.b(w01x1[4]),.cin(w02x2[4]),.s(sum_arr0[4]),.cout(carry_arr0[4]));
.full_adder z0_6(.a(w00x0[5]),.b(w01x1[5]),.cin(w02x2[5]),.s(sum_arr0[5]),.cout(carry_arr0[5]));
.full_adder z0_7(.a(w00x0[6]),.b(w01x1[6]),.cin(w02x2[6]),.s(sum_arr0[6]),.cout(carry_arr0[6]));

.full_adder z1_0(.a(w10x0[0]),.b(w11x1[0]),.cin(w12x2[0]),.s(sum_arr1[0]),.cout(carry_arr1[0]));
.full_adder z1_1(.a(w10x0[1]),.b(w11x1[1]),.cin(w12x2[1]),.s(sum_arr1[1]),.cout(carry_arr1[1]));
.full_adder z1_3(.a(w10x0[2]),.b(w11x1[2]),.cin(w12x2[2]),.s(sum_arr1[2]),.cout(carry_arr1[2]));
.full_adder z1_4(.a(w10x0[3]),.b(w11x1[3]),.cin(w12x2[3]),.s(sum_arr1[3]),.cout(carry_arr1[3]));
.full_adder z1_5(.a(w10x0[4]),.b(w11x1[4]),.cin(w12x2[4]),.s(sum_arr1[4]),.cout(carry_arr1[4]));
.full_adder z1_6(.a(w10x0[5]),.b(w11x1[5]),.cin(w12x2[5]),.s(sum_arr1[5]),.cout(carry_arr1[5]));
.full_adder z1_7(.a(w10x0[6]),.b(w11x1[6]),.cin(w12x2[6]),.s(sum_arr1[6]),.cout(carry_arr1[6]));

._9bit_kogge(.a({2{sum_arr0[6]},sum_arr0}),.b({carry_arr0[6],carry_arr0,0}),.)



