//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2025 BIA-Technologies Limited Liability Company
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//
//©///////////////////////////////////////////////////////////////////////////©//

// The data processor is based on the solution https://infostart.ru/1c/tools/1691321/ by ZhokhovM
// It allows unpacking, modifying and packing the internal files of a data processor
#If Server Or ThickClientOrdinaryApplication Or ExternalConnection Then

#Region VariableDescription

// Stores the information about the data processor files
Var ProcessorFiles;

#EndRegion

#Region Public

// Loads the template.
// 	Loads the data processor for further work with it
// Parameters:
//  TemplateData - Undefined - the default data processor template is used (see: templates. DataProcessorTemplate)
//               - BinaryData - data of the data processor being edited
Procedure LoadTemplate(Val TemplateData = Undefined) Export
	
	If TemplateData = Undefined Then
		TemplateData = GetTemplate("DataProcessorTemplate");
	EndIf;
	
	Stream = TemplateData.OpenStreamForRead();
	WriteParameters = NewWriteParameters();
	Try
		ProcessorFiles = ReadContainer(Stream, WriteParameters, True);
		Stream.Close();
	Except
		Stream.Close();
		Raise;
	EndTry;
	
EndProcedure

// Returns the file list of the loaded data processor
//
// Returns:
//  Array of see NewContentsRecord - data processor files
Function ProcessorFiles() Export
	
	Return ProcessorFiles;
	
EndFunction

// Sets the data of an internal data processor file.
//
// Parameters:
//  FullFileName - String - full file name, the path separator is `/`
//  Text - String - new text of the file
Procedure SetFileData(FullFileName, Text) Export
	
	File = FindFile(FullFileName);
	If File.IsContainer Then
		Raise StrTemplate("%1 is a container, but a regular file is expected", FullFileName);
	EndIf;
	
	File.Data = GetBinaryDataFromString(Text, TextEncoding.UTF8, False);
	
EndProcedure

// Returns the file text
//
// Parameters:
//  FullFileName - String - full file name, the path separator is `/`
//
// Returns:
//  String - file text
Function FileText(FullFileName) Export
	
	File = FindFile(FullFileName);
	If File.IsContainer Then
		Raise StrTemplate("%1 is a container, but a regular file is expected", FullFileName);
	EndIf;
	
	Return GetStringFromBinaryData(File.Data);
	
EndFunction

// Builds the data processor from the files
//
// Returns:
//  BinaryData - the data processor
Function BuildProcessor() Export
	
	WriteParameters = NewWriteParameters();
	WriteStream = New MemoryStream();
	WriteContainer(WriteStream, ProcessorFiles, WriteParameters, True);
	Return WriteStream.CloseAndGetBinaryData();
	
EndFunction

#EndRegion

#Region Private

#Region Reading

Function ReadContainer(Stream, WriteParameters, Unpack)
	
	ContainerHeaderSize = 16;
	
	ContentsStream = DocumentStream(Stream, WriteParameters, ContainerHeaderSize);
	ContentsIndex = ContentsIndex(ContentsStream, WriteParameters); // Skip the container header - 16 bytes
	ContentsStream.Close();
	
	LoadFiles(Stream, WriteParameters, ContentsIndex, Unpack);
	
	Return ContentsIndex;
	
EndFunction

Procedure LoadFiles(Stream, WriteParameters, ContentsIndex, Unpack)
	
	For Each RecordItem In ContentsIndex Do
		RecordItem.FileName = FileNameFromAttributes(Stream, WriteParameters, RecordItem.FileHeaderAddress);
		Data = FileData(Stream, WriteParameters, RecordItem.FileBodyAddress, Unpack);
		RecordItem.IsContainer = IsContainer(Data);
		
		If RecordItem.IsContainer Then
			NestedStream = Data.OpenStreamForRead();
			ContainerData = ReadContainer(NestedStream, WriteParameters, False);
			NestedStream.Close();
			RecordItem.Data = ContainerData;
		Else
			RecordItem.Data = Data;
		EndIf;
		
	EndDo;
	
EndProcedure

Function FileNameFromAttributes(Stream, WriteParameters, FileAttributesAddress)
	
	DateBlockSize = 20;
	
	FileAttributesStream = DocumentStream(Stream, WriteParameters, FileAttributesAddress);
	Reader = New DataReader(FileAttributesStream, TextEncoding.UTF16, ByteOrder.LittleEndian, , Char(0));
	Reader.Skip(DateBlockSize); // Attributes
	FileName = TrimR(Reader.ReadLine());
	FileAttributesStream.Close();
	
	Return FileName;
	
EndFunction

Function FileData(Stream, WriteParameters, FileDataAddress, Unpack)
	
	DataStream = DocumentStream(Stream, WriteParameters, FileDataAddress);
	Data = DataStream.CloseAndGetBinaryData();
	DataStream.Close();
	
	If Unpack Then
		Data = UnpackData(Data);
	EndIf;
	
	Return Data;
	
EndFunction

Function UnpackData(Val BinaryData)
	
	Header64 = "AgFTS2/0iI3BTqDV67a9oKcNAFEArv89AAAAAAAAAO+7v3siIyIsODcxMjYyMDAt
		|M2U5OC00NGUwLWI5MzEtY2NiMWQ3ZWRjNDk3LA0KezEsDQp7MH0NCn0NCn0AAAAA
		|//////////8=";
	ValueStorageHeader = Base64Value(Header64);
	
	Stream = New MemoryStream;
	HeaderStream = ValueStorageHeader.OpenStreamForRead();
	HeaderStream.CopyTo(Stream);
	HeaderStream.Close();
	DataStream = BinaryData.OpenStreamForRead();
	DataStream.CopyTo(Stream);
	DataStream.Close();
	MergedFile = Stream.CloseAndGetBinaryData();
	ValueStorage = XMLValue(Type("ValueStorage"), Base64String(MergedFile));
	
	Try
		UnpackedData = ValueStorage.Get();
	Except
		UnpackedData = GetBinaryDataFromHexString("");
	EndTry;
	
	Return UnpackedData;
	
EndFunction

Function BlockHeader(Reader)
	
	CarriageReturn = 13;
	LineFeed = 10;
	
	If Reader.ReadByte() <> CarriageReturn Or Reader.ReadByte() <> LineFeed Then
		Raise "The block header must start with `0D 0A`";
	EndIf;
	
	FileLength = HeaderNumber(Reader);
	Reader.Skip(1); // Space 20
	BlockLength = HeaderNumber(Reader);
	Reader.Skip(1); // Space 20
	NextBlock = HeaderNumber(Reader);
	Reader.Skip(3); // 20 0D 0A
	
	Reader.Close();
	HeaderData = New Structure("FileLength, BlockLength, NextBlock", FileLength, BlockLength, NextBlock);
	
	Return HeaderData;
	
EndFunction

Function DocumentStream(InputStream, WriteParameters, BlockAddress)
	RemainingToRead = -1;
	
	NextBlock = BlockAddress;
	MaxInteger = WriteParameters.MaxInteger;
	IsFirstBlock = True;
	
	While NextBlock < MaxInteger Do
		
		If Not IsFirstBlock Or RemainingToRead = 0 Then
			Raise "Error reading the stream from the container. All bytes are read, but the block chain is not finished.";
		EndIf;
		
		InputStream.Seek(NextBlock, PositionInStream.Begin);
		Reader = New DataReader(InputStream, TextEncoding.ANSI, ByteOrder.LittleEndian);
		
		Header = BlockHeader(Reader);
		NextBlock = Header.NextBlock;
		
		If Header.BlockLength = 0 Then
			Raise "Error reading the stream from the container. The block length is 0.";
		EndIf;
		
		If IsFirstBlock Then
			RemainingToRead = Header.FileLength;
			WriteStream = New MemoryStream(Header.FileLength);
			Writer = New DataWriter(WriteStream); // assemble the document from several blocks
			IsFirstBlock = False;
		EndIf;
		
		BytesToRead = Min(Header.BlockLength, RemainingToRead);
		Buffer = Reader.ReadIntoBinaryDataBuffer(BytesToRead);
		Reader.Close();
		Writer.WriteBinaryDataBuffer(Buffer);
		RemainingToRead = RemainingToRead - BytesToRead;
	EndDo;
	
	Writer.Close();
	
	If RemainingToRead > 0 Then
		Raise "Error reading the stream from the container. The stream is not read completely, but the block chain is finished.";
	EndIf;
	
	WriteStream.Seek(0, PositionInStream.Begin);
	
	Return WriteStream;
	
EndFunction

Function ContentsIndex(Stream, WriteParameters)
	
	Reader = New DataReader(Stream, , ByteOrder.LittleEndian);
	ContentsIndex = New Array;
	
	While True Do
		
		RecordItem = NewContentsRecord();
		RecordItem.FileHeaderAddress = Reader.ReadInt32();
		
		If RecordItem.FileHeaderAddress = Undefined Then
			Break;
		EndIf;
		
		RecordItem.FileBodyAddress = Reader.ReadInt32();
		Reader.Skip(WriteParameters.AddressFieldSize); // 4 bytes reserved field (7FFFFFFF)
		
		ContentsIndex.Add(RecordItem);
		
	EndDo;
	
	Return ContentsIndex;
	
EndFunction

Function HeaderNumber(Reader)
	
	FieldSize = 8;
	Value = "0x" + Reader.ReadChars(FieldSize);
	Return NumberFromHexString(Value);
	
EndFunction

Function IsContainer(Data)
	
	MaxInteger = 2147483647;
	Reader = New DataReader(Data);
	Flag = Reader.ReadInt32();
	Reader.Close();
	
	Return Flag = MaxInteger;
	
EndFunction

#EndRegion

#Region Writing

Procedure WriteContainer(Stream, Files, WriteParameters, Pack, AlignContents = True)
	
	WriteContainerHeader(Stream, WriteParameters, Files);
	
	AddressingFieldCount = 3;
	ContentsSize = Files.Count() * WriteParameters.AddressFieldSize * AddressingFieldCount;
	ContentsPosition = ReserveContentsSpace(Stream, WriteParameters, ContentsSize, AlignContents);
	
	Contents = New BinaryDataBuffer(ContentsSize, ByteOrder.LittleEndian);
	ContentsStream = New MemoryStream(Contents);
	ContentsWriter = New DataWriter(ContentsStream);
	
	For Each File In Files Do
		
		DocumentAddress = WriteFile(Stream, File, WriteParameters, Pack);
		
		ContentsWriter.WriteInt32(DocumentAddress.AttributesAddress);
		ContentsWriter.WriteInt32(DocumentAddress.DataAddress);
		ContentsWriter.WriteBinaryDataBuffer(WriteParameters.ContentsSeparator);
		
	EndDo;
	
	ContentsWriter.Close();
	ContentsStream.Close();
	
	Stream.Seek(ContentsPosition, PositionInStream.Begin);
	WriteDocument(Stream, Contents, WriteParameters, False, AlignContents);
	
EndProcedure

Procedure WriteContainerHeader(Stream, WriteParameters, Files)
	
	Writer = New DataWriter(Stream, , ByteOrder.LittleEndian);
	Writer.WriteInt32(WriteParameters.MaxInteger);
	Writer.WriteInt32(WriteParameters.ContentBlockSize); // default block size
	Writer.WriteInt32(Files.Count());
	Writer.WriteInt32(0);
	Writer.Close();
	
EndProcedure

Function ReserveContentsSpace(Stream, WriteParameters, ContentsSize, AlignContents)
	
	ContentsPosition = Stream.CurrentPosition();
	If AlignContents Then
		ReservedSize = Max(ContentsSize, WriteParameters.ContentBlockSize) + WriteParameters.BlockHeaderSize;
	Else
		ReservedSize = ContentsSize + WriteParameters.BlockHeaderSize;
	EndIf;
	
	Stream.Write(New BinaryDataBuffer(ReservedSize, ByteOrder.LittleEndian), 0, ReservedSize); // Reserve space for the contents
	
	Return ContentsPosition;
	
EndFunction

Function WriteFile(Stream, FileDescription, WriteParameters, Pack)
	
	If FileDescription.IsContainer Then
		ContainerStream = New MemoryStream();
		WriteContainer(ContainerStream, FileDescription.Data, WriteParameters, False, False);
		FileContent = ContainerStream.CloseAndGetBinaryData();
	Else
		FileContent = FileDescription.Data;
	EndIf;
	
	AttributesBuffer = FileAttributes(FileDescription.FileName);
	
	AttributesAddress = WriteDocument(Stream, AttributesBuffer, WriteParameters, False, False);
	DataAddress = WriteDocument(Stream, FileContent, WriteParameters, Pack, True);
	
	Return New Structure("AttributesAddress, DataAddress", AttributesAddress, DataAddress);
	
EndFunction

Function FileAttributes(FileName)
	
	FileNameBuffer = GetBinaryDataBufferFromString(FileName, TextEncoding.UTF16);
	
	// BSLLS:MagicNumber-off
	AttributesBuffer = New BinaryDataBuffer(FileNameBuffer.Size + 24);
	AttributesBuffer.WriteInt64(0, DateToNumber(CurrentSessionDate()));
	AttributesBuffer.WriteInt64(8, DateToNumber(CurrentSessionDate()));
	AttributesBuffer.WriteInt32(16, 0);
	AttributesBuffer.Write(20, FileNameBuffer);
	// BSLLS:MagicNumber-on
	
	Return AttributesBuffer;
	
EndFunction

Function WriteDocument(WriteStream, DataSource, WriteParameters, Pack = False, Align = True)
	
	Position = WriteStream.CurrentPosition();
	
	If TypeOf(DataSource) = Type("BinaryDataBuffer") Then
		DocumentData = GetBinaryDataFromBinaryDataBuffer(DataSource);
	ElsIf Pack Then
		DocumentData = CompressBinaryData(DataSource);
	Else
		DocumentData = DataSource;
	EndIf;
	
	DataSize = DocumentData.Size();
	BlockSize = ?(Not Align, DataSize, Max(WriteParameters.ContentBlockSize, DataSize));
	
	DocumentWriter = New DataWriter(WriteStream);
	
	WriteBlockHeader(DocumentWriter, WriteParameters, DataSize, BlockSize);
	DocumentWriter.Write(DocumentData);
	
	ToAppend = BlockSize - DataSize;
	
	If Align And ToAppend > 0 Then
		DocumentWriter.WriteBinaryDataBuffer(New BinaryDataBuffer(ToAppend));
	EndIf;
	
	DocumentWriter.Close();
	
	Return Position;
	
EndFunction

Procedure WriteBlockHeader(Writer, WriteParameters, Size, BlockSize)
	
	CarriageReturn = 13;
	LineFeed = 10;
	Space = 32;
	
	Writer.WriteByte(CarriageReturn);
	Writer.WriteByte(LineFeed);
	Writer.WriteBinaryDataBuffer(BytesFromNumber(Size, WriteParameters.AddressFieldSize));
	Writer.WriteByte(Space);
	Writer.WriteBinaryDataBuffer(BytesFromNumber(BlockSize, WriteParameters.AddressFieldSize));
	Writer.WriteByte(Space);
	Writer.WriteBinaryDataBuffer(WriteParameters.LastBlockAddress);
	Writer.WriteByte(Space);
	Writer.WriteByte(CarriageReturn);
	Writer.WriteByte(LineFeed);
	
EndProcedure

Function BytesFromNumber(Number, Size)
	
	Buffer = New BinaryDataBuffer(Size);
	Buffer.WriteInt32(0, Number, ByteOrder.BigEndian);
	
	Hex = GetHexStringFromBinaryDataBuffer(Buffer);
	Return GetBinaryDataBufferFromString(Lower(Hex));
	
EndFunction

Function DateToNumber(DateValue)
	
	Multiplier = 10000; // Time expressed as the number of 100-microsecond intervals elapsed since the beginning of our era (01.01.0001 00:00:00)
	
	Return (DateValue - '0001.01.01') * Multiplier;
	
EndFunction

Function CompressBinaryData(BinaryData)
	
	TempFileName = GetTempFileName();
	BinaryData.Write(TempFileName);
	CompressedFile = CompressFile(TempFileName);
	DeleteFiles(TempFileName); // BSLLS:UsingSynchronousCalls-off
	
	Return CompressedFile;
	
EndFunction

Function CompressFile(FileNameToCompress)
	
	DataStream = New MemoryStream;
	
	ZipWriter = New ZipFileWriter(DataStream, , , ZIPCompressionMethod.Deflate, ZIPCompressionLevel.Optimal);
	ZipWriter.Add(FileNameToCompress);
	ZipWriter.Write();
	
	// BSLLS:MagicNumber-off
	DataStream.Seek(18, PositionInStream.Begin);
	
	Buffer = New BinaryDataBuffer(12, ByteOrder.LittleEndian);
	DataStream.Read(Buffer, 0, 12);
	CompressedDataSize = Buffer.ReadInt32(0);
	FileNameSize = Buffer.ReadInt16(8);
	ExtraFileNameSize = Buffer.ReadInt16(10);
	// BSLLS:MagicNumber-on
	
	DataStream.Seek(FileNameSize + ExtraFileNameSize, PositionInStream.Current);
	
	CompressedDataBuffer = New BinaryDataBuffer(CompressedDataSize);
	DataStream.Read(CompressedDataBuffer, 0, CompressedDataSize);
	DataStream.Close();
	
	Return GetBinaryDataFromBinaryDataBuffer(CompressedDataBuffer);
	
EndFunction

#EndRegion

#Region FileOperations

Function FindFile(FullFileName)
	
	Path = StrSplit(FullFileName, "/");
	
	Files = ProcessorFiles();
	For Index = 0 To Path.UBound() Do
		
		FoundFile = Undefined;
		For Each File In Files Do
			If StrCompare(File.FileName, Path[Index]) = 0 Then
				FoundFile = File;
				Break;
			EndIf;
		EndDo;
		
		If FoundFile = Undefined Then
			Raise "Failed to find the file " + FullFileName;
		EndIf;
		
		If Index < Path.UBound() Then
			If Not FoundFile.IsContainer Then
				Raise StrTemplate("%1 must be a container", Path[Index]);
			EndIf;
			Files = FoundFile.Data;
		EndIf;
	EndDo;
	
	Return FoundFile;
	
EndFunction

#EndRegion

Function NewContentsRecord()
	
	RecordItem = New Structure();
	RecordItem.Insert("FileHeaderAddress", 0);
	RecordItem.Insert("FileBodyAddress", 0);
	RecordItem.Insert("FileName", "");
	RecordItem.Insert("IsContainer", False);
	RecordItem.Insert("Data", Undefined);
	
	Return RecordItem;
	
EndFunction

Function NewWriteParameters()
	
	// BSLLS:MagicNumber-off
	WriteParameters = New Structure;
	WriteParameters.Insert("ContainerHeaderSize", 16);
	WriteParameters.Insert("BlockHeaderSize", 31);
	WriteParameters.Insert("AddressFieldSize", 4);
	WriteParameters.Insert("ContentsSeparator", GetBinaryDataBufferFromHexString("FFFFFF7F"));
	WriteParameters.Insert("Offset", 0);
	WriteParameters.Insert("MaxInteger", 2147483647);
	WriteParameters.Insert("ContentsBlockSize", 512);
	WriteParameters.Insert("ContentBlockSize", 512);
	WriteParameters.Insert("LastBlockAddress", GetBinaryDataBufferFromHexString("3766666666666666"));
	// BSLLS:MagicNumber-on
	
	Return WriteParameters;
	
EndFunction

#EndRegion

#EndIf