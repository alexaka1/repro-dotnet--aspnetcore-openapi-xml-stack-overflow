param(
    [int]$Count = 12000,
    [string]$Configuration = 'Debug',
    [switch]$NoParameterComments
)

@(
    '/// <summary>Example</summary>'
    'public interface IExample'
    '{'
    for ($i = 0; $i -lt $Count; $i++) {
        '    /// <summary>Example</summary>'
        if (-not $NoParameterComments) {
            '    /// <param name="a">First</param>'
            '    /// <param name="b">Second</param>'
            '    /// <param name="c">Third</param>'
            '    /// <param name="d">Fourth</param>'
        }
        "    void Method$i(int a, int b, int c, int d);"
    }
    '}'
) | Set-Content -Encoding utf8 Example.cs

dotnet build --configuration $Configuration
exit $LASTEXITCODE
