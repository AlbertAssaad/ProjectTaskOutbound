tableextension 50250 "Project Task Outbound Ext" extends "Project Task"
{
    fields
    {
        field(50250; "External Todo Id"; Integer)
        {
            Caption = 'External Todo Id';
            DataClassification = CustomerContent;
        }
        field(50251; "External Title"; Text[250])
        {
            Caption = 'External Title';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50252; "Last Sync At"; DateTime)
        {
            Caption = 'Last Sync At';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50253; "Last Sync Status"; Text[100])
        {
            Caption = 'Last Sync Status';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50254; "Outbound Ref No."; Integer)
        {
            Caption = 'Outbound Ref No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}