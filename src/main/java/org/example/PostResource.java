package org.example;

import jakarta.inject.Inject;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.POST;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.PathParam;
import org.eclipse.microprofile.openapi.annotations.Operation;
import org.eclipse.microprofile.openapi.annotations.media.Content;
import org.eclipse.microprofile.openapi.annotations.media.Schema;
import org.eclipse.microprofile.openapi.annotations.parameters.Parameter;
import org.eclipse.microprofile.openapi.annotations.responses.APIResponse;
import org.eclipse.microprofile.openapi.annotations.tags.Tag;
import org.eclipse.microprofile.rest.client.inject.RestClient;

import java.util.List;

@Path("/api/posts")
@Tag(name = "Posts", description = "Operations for managing posts")
public class PostResource {

    @Inject
    @RestClient
    PostClient postClient;

    @GET
    @Operation(summary = "Get all posts", description = "Retrieves all posts from the external API")
    @APIResponse(responseCode = "200", description = "List of posts",
            content = @Content(schema = @Schema(implementation = Post.class)))
    public List<Post> getAllPosts() {
        return postClient.getAll();
    }

    @GET
    @Path("/{id}")
    @Operation(summary = "Get post by ID", description = "Retrieves a single post by its ID")
    @APIResponse(responseCode = "200", description = "The post",
            content = @Content(schema = @Schema(implementation = Post.class)))
    public Post getPost(
            @Parameter(description = "Post ID", required = true)
            @PathParam("id") Long id) {
        return postClient.getById(id);
    }

    @POST
    @Operation(summary = "Create post", description = "Creates a new post")
    @APIResponse(responseCode = "200", description = "The created post",
            content = @Content(schema = @Schema(implementation = Post.class)))
    public Post createPost(Post post) {
        return postClient.create(post);
    }
}
