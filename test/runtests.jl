using Base64
using PlutoMonacoDiffViewer
using Test

function render(left, right, height)
    html = repr(MIME"text/html"(), MonacoDiffViewer(left, right; height))
    script = match(r"data:text/javascript;base64,([A-Za-z0-9+/=]+)", html)
    return html, String(base64decode(only(script.captures)))
end

@testset "MonacoDiffViewer" begin
    left, right = "変数 = π\n", "変数 = 🌸\n"
    html, js = render(left, right, 320)
    @test occursin("320px", html)
    @test !occursin(left, html)
    @test occursin(base64encode(left), js)
    @test occursin(base64encode(right), js)
    id = match(r"monaco-diffviewer-[a-f0-9-]+", html).match
    @test occursin(id, js)
    other, _ = render(left, right, 480)
    @test !occursin(id, other)
    @test occursin("480px", other)
    if Sys.which("node") !== nothing
        @test success(`node $(joinpath(@__DIR__, "viewer.cjs")) $js $left $right $id`)
    else
        @test_skip "Install Node.js to exercise Monaco model creation"
    end
end
