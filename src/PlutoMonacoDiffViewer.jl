module PlutoMonacoDiffViewer

using UUIDs: uuid4
using Base64: base64encode
using HypertextLiteral: @htl
export MonacoDiffViewer

#=
using PlutoUI: @bind

function simple_comparision_textfield(default_common, default_codeA, default_codeB)
    default_code_common = """
    # common code
    using InteractiveUtils
    """

    default_codeA = """
    # codeA
    """

    default_codeB = """
    # codeB
    """

    ui_common = @bind code_common PlutoUI.TextField((84, 10), default=default_code_common)
    ui_codeA = @bind codeA PlutoUI.TextField((40, 8), default=default_codeA)
    ui_codeB = @bind codeB PlutoUI.TextField((40, 8), default=default_codeB)

    return PlutoUI.ExperimentalLayout.vbox(
        [
            ui_common,
            PlutoUI.ExperimentalLayout.hbox([ui_codeA, Text(" "), ui_codeB])
        ]
        
    )
end
=#

function monaco_diffviewer_js(o1::String, o2::String, container_id)
    return """
function decodeBase64(encoded) {
    const bytes = Uint8Array.from(atob(encoded), c => c.charCodeAt(0));
    return new TextDecoder("utf-8", { ignoreBOM: true }).decode(bytes);
}

require.config({ paths: { vs: 'https://cdnjs.cloudflare.com/ajax/libs/monaco-editor/0.52.0/min/vs' }});

require(['vs/editor/editor.main'], () => {
    const container = document.getElementById('$container_id');
    if (!container) return;
    const diffEditor = monaco.editor.createDiffEditor(container);
    let originalTxt = decodeBase64("$(base64encode(o1))");
    let modifiedTxt = decodeBase64("$(base64encode(o2))");
    diffEditor.setModel({
        original: monaco.editor.createModel(originalTxt, 'julia'),
        modified: monaco.editor.createModel(modifiedTxt, 'julia')
    });
});
"""
end

function MonacoDiffViewer(o1::String, o2::String; height=400)
    container_id = "monaco-diffviewer-$(uuid4())"
    b64diff = base64encode(monaco_diffviewer_js(o1, o2, container_id))
    b64diff = "data:text/javascript;base64,$(b64diff)"
    return @htl """
    <script src="https://cdnjs.cloudflare.com/ajax/libs/require.js/2.3.7/require.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/monaco-editor/0.52.0/min/vs/loader.js"></script>

    <div id=$(container_id) class="pluto-monaco-diffviewer"
         style="height: $(height)px; padding: 0 max(10px, 1%); border: 1px solid #ddd;"></div>
    <script type="text/javascript" src="$(b64diff)"></script>
    """
end

end # module PlutoMonacoDiffViewer
