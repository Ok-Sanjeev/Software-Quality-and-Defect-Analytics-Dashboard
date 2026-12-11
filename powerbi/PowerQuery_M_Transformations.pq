// Power Query M Transformations for Cleansing & Loading QA Datasets
let
    ExecSource = Csv.Document(File.Contents("../data/raw/test_executions_raw.csv"), [Delimiter=",", Columns=9, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    ExecHeaders = Table.PromoteHeaders(ExecSource, [PromoteAllScalars=true]),
    ExecTrimmed = Table.TransformColumns(ExecHeaders, {
        {"execution_id", Text.Trim, type text},
        {"sprint", Text.Trim, type text},
        {"status", each Text.Proper(Text.Trim(_)), type text},
        {"defect_id", Text.Trim, type text}
    }),
    ExecTyped = Table.TransformColumnTypes(ExecTrimmed, {
        {"execution_date", type date},
        {"duration_sec", type number}
    }),
    ExecDeduped = Table.Distinct(ExecTyped, {"execution_id"})
in
    ExecDeduped
