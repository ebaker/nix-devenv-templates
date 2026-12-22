using Godot;
using twodog.Testing;
using twodog.Testing.Xunit;

namespace Game.Tests;

[Collection<HeadlessCollection>]
public sealed class MainSceneTests(HeadlessFixture godot)
{
    [Fact]
    public void MainScene_CanBeInstantiated()
    {
        var mainScene = (string)ProjectSettings.GetSetting("application/run/main_scene", "");
        Assert.SkipWhen(mainScene == "", "No run/main_scene configured in project.godot");
        using var scene = GD.Load<PackedScene>(mainScene);

        Assert.NotNull(scene);
        var instance = scene.Instantiate();
        try
        {
            godot.Tree.Root.AddChild(instance);
            Assert.True(instance.IsInsideTree());
            Assert.Same(godot.Tree.Root, instance.GetParent());
        }
        finally
        {
            instance.Free();
        }
    }
}
