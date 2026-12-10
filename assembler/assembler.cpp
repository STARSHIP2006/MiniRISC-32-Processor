#include <bits/stdc++.h>
using namespace std;

string get_18_bit_num(int x){
    string s = bitset<18>(static_cast<uint32_t>(x)).to_string();
    return s;
}

struct instruction{
    string opcode;
    string funct;
    char type;
};

unordered_map<string, instruction> instmap{
    {"ADD",  {"000000", "000001", 'R'}},
    {"SUB",  {"000000", "000010", 'R'}},
    {"AND",  {"000000", "000011", 'R'}},
    {"OR",   {"000000", "000100", 'R'}},
    {"XOR",  {"000000", "000101", 'R'}},
    {"NOR",  {"000000", "000110", 'R'}},
    {"NOT",  {"000000", "000111", 'R'}},
    {"SLL",  {"000000", "001000", 'R'}},
    {"SRL",  {"000000", "001001", 'R'}},
    {"SRA",  {"000000", "001010", 'R'}},
    {"SLT",  {"000000", "001011", 'R'}},
    {"SGT",  {"000000", "001100", 'R'}},
    {"MUL",  {"000000", "001101", 'R'}},
    {"MAC",  {"000000", "001110", 'R'}},
    {"ADDI", {"000001", "000000", 'I'}},
    {"SUBI", {"000010", "000000", 'I'}},
    {"LI",   {"000011", "000000", 'I'}},
    {"LD",   {"000100", "000000", 'I'}},
    {"ST",   {"000101", "000000", 'I'}},
    {"SLLI", {"001100", "000000", 'I'}},
    {"SRLI", {"001101", "000000", 'I'}},
    {"SRAI", {"001110", "000000", 'I'}},
    {"BEQ",  {"000110", "000000", 'C'}},
    {"BNE",  {"000111", "000000", 'C'}},
    {"BLT",  {"001000", "000000", 'C'}},
    {"JMP",  {"001001", "000000", 'C'}},
    {"JAL",  {"001010", "000000", 'C'}},
    {"JR",   {"001011", "000000", 'C'}},
    {"NOP",  {"111110", "000000", 'C'}},
    {"HALT", {"111111", "000000", 'C'}}
};

unordered_map<string, string> regmap{
    {"R0", "0000"},
    {"R1", "0001"},
    {"R2", "0010"},
    {"R3", "0011"},
    {"R4", "0100"},
    {"R5", "0101"},
    {"R6", "0110"},
    {"R7", "0111"},
    {"R8", "1000"},
    {"R9", "1001"},
    {"R10","1010"},
    {"R11","1011"},
    {"R12","1100"},
    {"R13","1101"},
    {"R14","1110"},
    {"R15","1111"}
};
void parse(fstream &in, fstream &out){
    string input;
    string output;
    vector<string> output_lines;
    unordered_map<string, int> labels;
    vector<pair<int, string>> unresolved_labels;
    int line = 0;
    while(getline(in, input)){
        replace(input.begin(), input.end(), ',', ' ');
        // cout << input << endl;
        if (input.empty() || input[0] == '#') continue;
        stringstream ss(input);
        string curr;
        int wordnum = 1;
        instruction x;
        while(ss >> curr){
            if(curr[0] == '#'){
                break;
            }
            if(wordnum == 1){
                if(instmap.find(curr) == instmap.end()){
                    if (curr.back() == ':'){
                        labels[curr.substr(0, curr.size() - 1)] = output_lines.size();;
                        line--;
                        continue;
                    }
                    else{
                        cout << "Error: Invalid instruction " << curr << " at line " << line << endl;
                        return;
                    }
                }
                x = instmap[curr];
                output += x.opcode;
                wordnum++;
            }
            else{
                if(x.type == 'R'){
                    if(wordnum == 2 || wordnum == 3 || wordnum == 4){
                        if(regmap.find(curr) == regmap.end()){
                            cout << "Error: Invalid register " << curr << " at line " << line << endl;
                            return;
                        }
                        output += regmap[curr];
                    }
                    else{
                        cout << "Error: Too many arguments for instruction at line " << line << endl;
                        return;
                    }
                }
                else if(x.type == 'I'){
                    if(wordnum == 2){
                        if(regmap.find(curr) == regmap.end()){
                            cout << "Error: Invalid register " << curr << " at line " << line << endl;
                            return;
                        }
                        output += regmap[curr];
                    }
                    else if(wordnum == 3){
                        if(regmap.find(curr) != regmap.end()){
                            output += regmap[curr];
                        }
                        else if (x.opcode == "000011"){
                            output += "0000";
                            int imm = stoi(curr);
                            output += get_18_bit_num(imm);
                        }
                        else if (x.opcode == "000100" || x.opcode == "000101"){
                            size_t idx = curr.find("(");
                            if(idx == string::npos){
                                cout << "Error: Invalid memory access format " << curr << " at line " << line << endl;
                                return;
                            }
                            int imm = stoi(curr.substr(0, idx));
                            string imm_str = get_18_bit_num(imm);
                            size_t end_idx = curr.find(")", idx);
                            string reg = curr.substr(idx + 1, end_idx - idx - 1);
                            if(regmap.find(reg) == regmap.end()){
                                cout << "Error: Invalid register " << reg << " at line " << line << endl;
                                return;
                            }
                            output += regmap[reg];
                            output += imm_str;
                        }
                        else{
                            cout << "Error: Invalid register " << curr << " at line " << line << endl;
                            return;
                        }
                    }
                    else if(wordnum == 4){
                        int imm = stoi(curr);
                        output += get_18_bit_num(imm);
                    }
                    else{
                        cout << "Error: Too many arguments for instruction at line " << line << endl;
                        return;
                    }
                }
                else if(x.type == 'C'){
                    if(wordnum == 2 || wordnum == 3 || wordnum == 4){
                        if(regmap.find(curr) != regmap.end()){
                            output += regmap[curr];
                        }
                        else{
                            if(x.opcode == "001001"){
                                output += "00000000";
                            }
                            else if(x.opcode == "001010"){
                                output += "0000";
                            }
                            unresolved_labels.push_back({output_lines.size(), curr});
                        }
                    }
                    else{
                        cout << "Error: Too many arguments for instruction at line " << line << endl;
                        return;
                    }
                }
                wordnum++;
            }
        }
        if(x.type == 'R'){
            if(x.funct == "000111") output += "0000";
            output += x.funct;
        }
        line++;
        if(!output.empty()){
            output_lines.push_back(output);
            output.clear();
        }
    }
    for(auto &x : unresolved_labels){
        if(labels.find(x.second) == labels.end()){
            cout << "Error: Undefined label " << x.second << endl;
            return;
        }
        int label_line = labels[x.second];
        string label_line_str = get_18_bit_num(label_line - x.first);
        output_lines[x.first] += label_line_str;
    }
    for(int i = 0; i < output_lines.size(); i++){
        if(output_lines[i].size() != 32){
            output_lines[i] += string(32 - output_lines[i].size(), '0');
        }
        out << output_lines[i];
        if(i != output_lines.size() - 1){
            out << "," << endl;
        }
    }
    out << ";" << endl;
}

int main(int argc, char** argv){
    if(argc <= 1 || argc > 2){
        cout << "format: ./assemble <filename>" << endl;
        return 0;
    }
    string file_name = string(argv[1]);
    fstream file(file_name);
    fstream out("instructions.coe");
    out << "memory_initialization_radix=2;" << endl << "memory_initialization_vector=" << endl;
    parse(file, out);
}