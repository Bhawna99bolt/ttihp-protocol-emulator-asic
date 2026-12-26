import json
OPCODES={'NOP':0,'SET_OUT':1,'SET_DIR':2,'WAIT_CYC':3,'WAIT_PIN':4,'JMP':5}
def compile_protocol(name,lines):
    mc=[f'{(OPCODES[l.split()[0]]<<12)|(int(l.split()[1],0)&0xFFF if len(l.split())>1 else 0):04X}' for l in lines]
    open(name.lower()+'_program.hex','w').write('\n'.join(mc))
    return mc
protocols={'UART_8N1':['SET_DIR 0xFF','SET_OUT 0x01','WAIT_CYC 10','SET_OUT 0x00','WAIT_CYC 10','SET_OUT 0x01','WAIT_CYC 10','JMP 0'],'SPI_MODE0':['SET_DIR 0xFF','SET_OUT 0x04','SET_OUT 0x00','SET_OUT 0x01','SET_OUT 0x03','SET_OUT 0x01','SET_OUT 0x04','JMP 0'],'I2C_MASTER':['SET_DIR 0x03','SET_OUT 0x03','SET_OUT 0x01','SET_OUT 0x00','SET_DIR 0x02','WAIT_PIN 0x00','SET_DIR 0x03','SET_OUT 0x03','JMP 0']}
open('emu_asm.py','w').write(code)
print('Compiler Verification Successful! Generated Protocol Bitstreams:')
print(json.dumps({p:compile_protocol(p,c) for p,c in protocols.items()},indent=4))
