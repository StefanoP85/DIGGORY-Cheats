program Cheat;
{$M 2048, 0, 0}
uses Dos;

const
	ComFileName  = 'DIGGORY.COM';
	ExpectedSize = 4334;

type
	TExecBlock   = record
		EnvSeg     : Word;
		CmdLinePtr : Pointer;
		FCB1Ptr    : Pointer;
		FCB2Ptr    : Pointer;
		InitSPSS   : Pointer;
		InitIPCS   : Pointer;
	end;

var
	ComFile                : file;
	ExecBlock              : TExecBlock;
	ChildPSP               : Word;
	SaveSS, SaveSP, SaveBP : Word;

function CheckComSize: Boolean;
begin
	CheckComSize := False;
	FileMode := 0;
	Assign(ComFile, ComFileName);
	{$I-}
	Reset(ComFile, 1);
  {$I+}
  if IOResult = 0 then
  begin
    CheckComSize := (FileSize(ComFile) = ExpectedSize);
    Close(ComFile);
  end;
end;

function LoadComChild: Boolean;
var
	CmdLine : string;
  PName   : PChar;
  Ok      : Boolean;
begin
  CmdLine := #0;
  PName := ComFileName;
  FillChar(ExecBlock, SizeOf(ExecBlock), 0);
  ExecBlock.CmdLinePtr := @CmdLine[1];
  ExecBlock.FCB1Ptr    := Ptr(PrefixSeg, $005C);
  ExecBlock.FCB2Ptr    := Ptr(PrefixSeg, $006C);

  asm
    PUSH DS
    MOV  AX, SS
    MOV  ES, AX
    LDS  DX, PName
    LEA  BX, ExecBlock
    MOV  AX, $4B01
    INT  $21
    POP  DS
		JC   @Fail
    MOV  AH, $62
    INT  $21
    MOV  ChildPSP, BX
    MOV  BX, PrefixSeg
    MOV  AH, $50
    INT  $21
    MOV  Ok, 1
    JMP  @Done
  @Fail:
    MOV  Ok, 0
  @Done:
  end;
  LoadComChild := Ok;
end;

procedure ApplyDiggoryPatches;
begin
  { Nel disassemblato (che include i 100h del PSP), gli offset coincidono }
	{ con l'offset rispetto a ChildPSP:0000h una volta caricato il .COM. }
	{ 1) Disattiva la collisione con i nemici
		09A9h: JNZ 09AFh (75 04) -> JMP 09AFh (EB 04) }
	Mem[ChildPSP:$09A9] := $EB;
	Mem[ChildPSP:$09AA] := $04;

	{ 2) Disattiva il decremento della riserva di aria
		0AA5h: DEC BYTE [SI] (FE 0C) -> NOP NOP (90 90) }
	Mem[ChildPSP:$0AA5] := $90;
	Mem[ChildPSP:$0AA6] := $90;

	{ 3) Disattiva le collisioni in generale (i nemici non mangiano i funghi)
		0855h: MOV [DI], AL (88 05) -> NOP NOP (90 90) }
	Mem[ChildPSP:$0855] := $90;
	Mem[ChildPSP:$0856] := $90;
end;

procedure RunComChild; assembler;
asm
	MOV  BX, ChildPSP
	MOV  AH, $50
  INT  $21

  MOV  ES, BX
  MOV  WORD PTR [ES:$000A], OFFSET @AfterChild
  MOV  WORD PTR [ES:$000C], SEG @AfterChild

  MOV  SaveBP, BP
  MOV  SaveSS, SS
  MOV  SaveSP, SP

  { Per un .COM: SS = ES, SP = FFFEh (con 0000h in cima allo stack), CS:IP = ES:0100h }
  MOV  AX, ES
  MOV  SS, AX
	MOV  SP, $FFFE
  XOR  AX, AX
  PUSH AX
  MOV  AX, $0100
  PUSH ES
  PUSH AX

  MOV  AX, ES
  MOV  DS, AX
  XOR  AX, AX
  XOR  BX, BX
  XOR  CX, CX
  XOR  DX, DX
  XOR  SI, SI
  XOR  DI, DI
  XOR  BP, BP
  RETF

@AfterChild:
  MOV  AX, SEG @data
	MOV  DS, AX
  MOV  BP, SaveBP
  MOV  SS, SaveSS
  MOV  SP, SaveSP
end;

begin
  if not CheckComSize then
  begin
		Writeln('DIGGORY.COM not found or has size different to ', ExpectedSize, ' byte.');
		Halt(1);
	end;

	SwapVectors;
	if LoadComChild then
	begin
		ApplyDiggoryPatches;
		RunComChild;
	end;
	SwapVectors;
end.
