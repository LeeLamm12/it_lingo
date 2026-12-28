Add-Type -AssemblyName System.Drawing

$project = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$res = Join-Path $project 'android/app/src/main/res'
$icon = [System.Drawing.Image]::FromFile((Join-Path $project 'design/owl_mascot/app_icon.png'))
$foreground = [System.Drawing.Image]::FromFile((Join-Path $project 'design/owl_mascot/icon_foreground.png'))

function Save-ResizedImage {
    param(
        [System.Drawing.Image]$Image, [int]$Size, [double]$Scale, [string]$Path,
        [double]$FocusX = 0.5, [double]$FocusY = 0.5,
        [System.Drawing.Rectangle]$Crop = [System.Drawing.Rectangle]::Empty,
        [System.Drawing.Color]$Background = [System.Drawing.Color]::Transparent
    )
    $bitmap = [System.Drawing.Bitmap]::new($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.Clear($Background)
        $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        if ($Crop.IsEmpty) {
            $Crop = [System.Drawing.Rectangle]::new(0, 0, $Image.Width, $Image.Height)
        }
        $side = [int][Math]::Round($Size * $Scale)
        $width = $side
        $height = $side
        if ($Crop.Width -gt $Crop.Height) {
            $height = [int][Math]::Round($side * $Crop.Height / $Crop.Width)
        } elseif ($Crop.Height -gt $Crop.Width) {
            $width = [int][Math]::Round($side * $Crop.Width / $Crop.Height)
        }
        $left = [int][Math]::Round($Size / 2 - $width * $FocusX)
        $top = [int][Math]::Round($Size / 2 - $height * $FocusY)
        $destination = [System.Drawing.Rectangle]::new($left, $top, $width, $height)
        $graphics.DrawImage($Image, $destination, $Crop, [System.Drawing.GraphicsUnit]::Pixel)
        [System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($Path)) | Out-Null
        $bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $graphics.Dispose()
        $bitmap.Dispose()
    }
}

try {
    # Bỏ viền trong suốt và các điểm ảnh lẻ quanh hình nguồn.
    $scan = [System.Drawing.Bitmap]::new($icon)
    try {
        $left = $scan.Width; $right = -1; $top = $scan.Height; $bottom = -1
        for ($y = 0; $y -lt $scan.Height; $y++) {
            $count = 0
            for ($x = 0; $x -lt $scan.Width; $x++) {
                if ($scan.GetPixel($x, $y).A -gt 128) { $count++ }
            }
            if ($count -lt $scan.Width / 4) { continue }
            $top = [Math]::Min($top, $y); $bottom = $y
            for ($x = 0; $x -lt $scan.Width; $x++) {
                if ($scan.GetPixel($x, $y).A -gt 128) {
                    $left = [Math]::Min($left, $x); $right = [Math]::Max($right, $x)
                }
            }
        }
        if ($right -lt $left) { throw 'Không tìm thấy vùng icon.' }
        $iconCrop = [System.Drawing.Rectangle]::new($left, $top, $right - $left + 1, $bottom - $top + 1)
    } finally { $scan.Dispose() }
    $blue = [System.Drawing.ColorTranslator]::FromHtml('#0050FE')
    $densities = @(
        @{ Name = 'mdpi'; Factor = 1 },
        @{ Name = 'hdpi'; Factor = 1.5 },
        @{ Name = 'xhdpi'; Factor = 2 },
        @{ Name = 'xxhdpi'; Factor = 3 },
        @{ Name = 'xxxhdpi'; Factor = 4 }
    )
    foreach ($density in $densities) {
        $mipmap = Join-Path $res ("mipmap-" + $density.Name)
        $drawable = Join-Path $res ("drawable-" + $density.Name)
        Save-ResizedImage $icon ([int](48 * $density.Factor)) 1 (Join-Path $mipmap 'ic_launcher.png') 0.5 0.5 $iconCrop $blue
        # Căn theo mắt và mỏ, cho phép phần thân nằm ngoài vùng an toàn.
        Save-ResizedImage $foreground ([int](108 * $density.Factor)) 0.82 (Join-Path $mipmap 'ic_launcher_foreground.png') 0.52 0.67
        # Splash giữ toàn bộ hình trong vòng tròn 192/288 dp.
        Save-ResizedImage $foreground ([int](288 * $density.Factor)) 0.51 (Join-Path $drawable 'splash_owl.png')
    }
} finally {
    $icon.Dispose()
    $foreground.Dispose()
}
