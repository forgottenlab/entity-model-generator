package io.github.forgottenlab.emg.processor;

import javax.tools.DiagnosticCollector;
import javax.tools.JavaCompiler;
import javax.tools.JavaFileObject;
import javax.tools.StandardJavaFileManager;
import javax.tools.ToolProvider;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

record DiskCompilation(boolean successful, List<String> diagnostics, Path generatedSources, Path classOutput) {
    static DiskCompilation compileOnDisk(Path tempDir, JavaFileObject... sources) {
        JavaCompiler compiler = ToolProvider.getSystemJavaCompiler();
        if (compiler == null) {
            throw new AssertionError("A full JDK with javac is required");
        }

        Path sourceDirectory = tempDir.resolve("src");
        Path classOutput = tempDir.resolve("classes");
        Path generatedSources = tempDir.resolve("generated");

        try {
            Files.createDirectories(sourceDirectory);
            Files.createDirectories(classOutput);
            Files.createDirectories(generatedSources);
            List<Path> sourceFiles = new ArrayList<>();
            for (JavaFileObject source : sources) {
                String relativeName = source.getName().replace('\\', '/');
                while (relativeName.startsWith("/")) {
                    relativeName = relativeName.substring(1);
                }
                Path sourceFile = sourceDirectory.resolve(relativeName);
                Files.createDirectories(sourceFile.getParent());
                Files.writeString(sourceFile, source.getCharContent(false), StandardCharsets.UTF_8);
                sourceFiles.add(sourceFile);
            }

            DiagnosticCollector<JavaFileObject> diagnostics = new DiagnosticCollector<>();
            try (StandardJavaFileManager fileManager = compiler.getStandardFileManager(
                    diagnostics, Locale.ROOT, StandardCharsets.UTF_8)) {
                Iterable<? extends JavaFileObject> units = fileManager.getJavaFileObjectsFromPaths(sourceFiles);
                String classpath = System.getProperty(
                        "surefire.test.class.path",
                        System.getProperty("java.class.path")
                );
                List<String> options = List.of(
                        "--release", "17",
                        "-encoding", StandardCharsets.UTF_8.name(),
                        "-classpath", classpath,
                        "-d", classOutput.toString(),
                        "-s", generatedSources.toString()
                );
                JavaCompiler.CompilationTask task = compiler.getTask(
                        null, fileManager, diagnostics, options, null, units
                );
                task.setProcessors(List.of(new AutoModelProcessor()));
                boolean successful = task.call();
                List<String> messages = diagnostics.getDiagnostics().stream()
                        .map(diagnostic -> diagnostic.getKind() + ": " + diagnostic.getMessage(Locale.ROOT))
                        .toList();
                return new DiskCompilation(successful, messages, generatedSources, classOutput);
            }
        } catch (IOException exception) {
            throw new UncheckedIOException(exception);
        }
    }
}
