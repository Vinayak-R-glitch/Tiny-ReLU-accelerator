def inverter(binnum):
    inverted=""
    for i in binnum:
        if i=="0":inverted+="1"
        else: inverted+="0"
    return inverted
#weight array is of the form [w00 w01 w02 w10 w11 w12]
def compute(input_arr,weight_arr):
    for j in range(len(input_arr)):
        input_arr[j]=int("0b"+input_arr[j],2)
    for i in range(len(weight_arr)):
        if weight_arr[i][0]=="1":
            weight_arr[i]=-int("0b"+inverter(weight_arr[i]),2)+1
        else:
            weight_arr[i]=int("0b"+weight_arr[i],2)
    z0=weight_arr[0]*input_arr[0]+weight_arr[1]*input_arr[1]+weight_arr[2]*input_arr[2]
    z1=weight_arr[3]*input_arr[0]+weight_arr[4]*input_arr[1]+weight_arr[5]*input_arr[2]
    if z0<0: relu0=0
    else:relu0=bin(z0)[2:]
    if z1<0: relu1=0
    else: relu1=bin(z1)[2:]
    if relu1>relu0: class_out=1
    else:class_out=0
    return relu0,relu1,class_out
    
